#include <cuda_runtime.h>

constexpr int THREADS = 256;
constexpr int MAX_BLOCKS = 1024;

__global__ void dot_kernel(const float* A, const float* B, float* result, int N) {
    __shared__ float s[THREADS];
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int tid = threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    float value = 0;
    
    for (int i = idx; i < N; i += stride){
        value += A[i] * B[i];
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
        atomicAdd(result, s[0]);
    }
}

extern "C" void solve(const float* A, const float* B, float* result, int N) {
    int threads = 256;
    int blocks = (N + threads - 1) / threads;
    if (blocks > MAX_BLOCKS){
        blocks = MAX_BLOCKS;
    }
    cudaMemset(result, 0, sizeof(float));
    dot_kernel<<<blocks, threads>>>(A, B, result, N);
    cudaDeviceSynchronize();
}
