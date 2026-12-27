#include <cuda_runtime.h>
#include <math.h>
#include <float.h>

constexpr int THREADS = 256;

__device__ void combine(float& m, float& s, float m2, float s2) {
    if (m2 == -FLT_MAX) return;                 
    if (m  == -FLT_MAX) { m = m2; s = s2; return; }
    float mn = fmaxf(m, m2);
    s = s * expf(m - mn) + s2 * expf(m2 - mn);
    m = mn;
}

__device__ void block_reduce_online(float& max_value, float& total, float* max_partials, float* sum_partials){
    int tid = threadIdx.x;
    max_partials[tid] = max_value;
    sum_partials[tid] = total;
    __syncthreads();
    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            float a_max = max_partials[tid];
            float a_sum = sum_partials[tid];
            combine(a_max, a_sum, max_partials[tid + st], sum_partials[tid + st]);
            max_partials[tid] = a_max;
            sum_partials[tid] = a_sum;
        }
        __syncthreads();
    }
    
    max_value = max_partials[0];
    total = sum_partials[0];
    __syncthreads();
}

__global__ void cross_entropy_row_kernel(const float* logits, const int* target, float* loss, int B, int C) {
    __shared__ float max_partials[THREADS];
    __shared__ float sum_partials[THREADS];

    int tid = threadIdx.x;
    int rowNum = blockIdx.x;
    if (rowNum >= B){
        return;
    }
    const float* row = logits + (size_t)rowNum * C;
    float max_value = -FLT_MAX;
    float total = 0;

    for (int j = tid; j < C; j += blockDim.x){
        float cur_value = row[j];
        if (cur_value > max_value){
            total = total * expf(max_value - cur_value) + 1.0f;
            max_value = cur_value;
        } else {
            total += expf(cur_value - max_value);
        }
    }

    block_reduce_online(max_value, total, max_partials, sum_partials);
    if (tid == 0){
        int t = target[rowNum];
        atomicAdd(loss, logf(total) + max_value - row[t]);
    }
}

__global__ void cross_entropy_finalize_kernel(float* loss, int B) {
    loss[0] = loss[0] / B;
}

extern "C" void solve(const float* logits, const int* target, float* loss, int B, int C) {
    cudaMemset(loss, 0, sizeof(float));

    int threads = 256;
    dim3 blocks(B);
    cross_entropy_row_kernel<<<blocks, threads>>>(logits, target, loss, B, C);
    cross_entropy_finalize_kernel<<<1, 1>>>(loss, B);
    cudaDeviceSynchronize();
}