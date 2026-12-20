#include <cuda_runtime.h>

__global__ void block_sum_kernel(const float* input, float* partials, int N){
    __shared__ float s[256];
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int tid = threadIdx.x;
    float value = 0;
    if (idx < N){
        value = input[idx];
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
        partials[blockIdx.x] = s[0];
    }
}
__global__ void sum_kernel(const float* input, float* partials, float* result, int M) {
    __shared__ float s[256];
    int tid = threadIdx.x;
    float value = 0;
    for (int i = tid; i < M; i += blockDim.x){
        value += partials[i];
    }
    s[tid] = value;
    __syncthreads();

    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            s[tid] += s[tid + st];
        }
        __syncthreads();
    }
    if (tid == 0) {
        result[0] = s[0];
    }
}

extern "C" void solve(const float* input, float* result, int N) {
    int threads = 256;
    int blocks = (N + threads - 1) / threads;
    float* partials = nullptr;
    cudaMalloc(&partials, blocks * sizeof(float));
    block_sum_kernel<<<blocks, threads>>>(input, partials, N);
    sum_kernel<<<1, 256>>>(input, partials, result, blocks);
    cudaDeviceSynchronize();
    cudaFree(partials);
}
