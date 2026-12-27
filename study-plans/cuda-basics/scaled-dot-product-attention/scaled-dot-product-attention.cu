#include <cuda_runtime.h>
#include <math.h>
#include <float.h>

constexpr int THREADS = 256; 

__device__ float block_reduce_max(float v, float* s) {
    int tid = threadIdx.x;
    s[tid] = v;
    __syncthreads();
    for (int st = blockDim.x >> 1; st > 0; st >>= 1) {
        if (tid < st) s[tid] = fmaxf(s[tid], s[tid + st]);
        __syncthreads();
    }
    float result = s[0];
    __syncthreads();            // everyone has read s[0] before s is reused
    return result;
}

__device__ float block_reduce_sum(float v, float* s) {
    int tid = threadIdx.x;
    s[tid] = v;
    __syncthreads();
    for (int st = blockDim.x >> 1; st > 0; st >>= 1) {
        if (tid < st) s[tid] += s[tid + st];
        __syncthreads();
    }
    float result = s[0];
    __syncthreads();
    return result;
}

__global__ void scores_kernel(const float* Q, const float* K, float* scores, int N, int D) {
    int j = blockIdx.x * blockDim.x + threadIdx.x;
    int i = blockIdx.y * blockDim.y + threadIdx.y;
    if (i < N && j < N){
        float value = 0;
        for (int d = 0; d < D; d++){
            value += Q[i * D + d] * K[j * D + d];
        }
        scores[i * N + j] = value / sqrtf(float(D));
    }
}

__global__ void softmax_rows_kernel(float* scores, int N) {
    __shared__ float s[THREADS];
    int tid = threadIdx.x;
    float* row = scores + (size_t)blockIdx.x * N;    // row stride is N here

    // row max
    float local_max = -FLT_MAX;
    for (int j = tid; j < N; j += blockDim.x)
        local_max = fmaxf(local_max, row[j]);
    float m = block_reduce_max(local_max, s);

    // sum of exp(z - max)
    float local_sum = 0.0f;
    for (int j = tid; j < N; j += blockDim.x)
        local_sum += expf(row[j] - m);
    float S = block_reduce_sum(local_sum, s);

    for (int j = tid; j < N; j += blockDim.x)
        row[j] = expf(row[j] - m) / S;
}


__global__ void av_kernel(const float* attn, const float* V, float* output, int N, int D) {
    int j = blockIdx.x * blockDim.x + threadIdx.x;
    int i = blockIdx.y * blockDim.y + threadIdx.y;
    if (i < N && j < D){
        float value = 0;
        for (int k = 0; k < N; k++){
            value += attn[i * N + k] * V[k * D + j];
        }
        output[i * D + j] = value;
    }
}

extern "C" void solve(const float* Q, const float* K, const float* V, float* output, int N, int D) {
    float* scores;
    cudaMalloc(&scores, (size_t)N * N * sizeof(float));

    dim3 sThreads(16, 16);
    dim3 sBlocks((N + 15) / 16, (N + 15) / 16);
    scores_kernel<<<sBlocks, sThreads>>>(Q, K, scores, N, D);

    softmax_rows_kernel<<<N, 256>>>(scores, N);

    dim3 oThreads(16, 16);
    dim3 oBlocks((D + 15) / 16, (N + 15) / 16);
    av_kernel<<<oBlocks, oThreads>>>(scores, V, output, N, D);

    cudaDeviceSynchronize();
    cudaFree(scores);
}