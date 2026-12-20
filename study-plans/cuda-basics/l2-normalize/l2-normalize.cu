#include <cuda_runtime.h>
#include <math.h>

__global__ void reduce_sq_sum(const float* input, float* sumv, int N) {
    __shared__ float s[256];
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    float value = 0;
    if (idx < N){
        value = input[idx] * input[idx];
    }
    s[tid] = value;
    __syncthreads();

    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            s[tid] += s[tid + st];
        }
        __syncthreads();
    }

    if (tid == 0){
        atomicAdd(sumv, s[0]);
    }
}

__global__ void divide_by_sqrt(const float* input, float* output, const float* sumv, int N) {
    int idx = blockDim.x * blockIdx.x + threadIdx.x;
    float denominator = sqrt(*sumv);
    if (idx < N){
        output[idx] = input[idx] / denominator;
    }
}

extern "C" void solve(const float* input, float* output, int N) {
    float* d_sum;
    cudaMalloc(&d_sum, sizeof(float));
    cudaMemset(d_sum, 0, sizeof(float));

    int threads = 256;
    int blocks = (N + threads - 1) / threads;
    reduce_sq_sum<<<blocks, threads>>>(input, d_sum, N);
    divide_by_sqrt<<<blocks, threads>>>(input, output, d_sum, N);

    cudaDeviceSynchronize();
    cudaFree(d_sum);
}
