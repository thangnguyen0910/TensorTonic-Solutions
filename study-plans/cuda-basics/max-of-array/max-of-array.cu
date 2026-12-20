#include <cuda_runtime.h>
#include <float.h>

__global__ void block_max_kernel(const float* input, float* partials, int N){
    __shared__ float s[256];
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    float value = -FLT_MAX;
    if (idx < N){
        value = input[idx];
    }
    s[tid] = value;
    __syncthreads();

    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            s[tid] = fmaxf(s[tid], s[tid + st]);
        }

        __syncthreads();
    }
    if (tid == 0){
        partials[blockIdx.x] = s[0];
    }
}

__global__ void max_kernel(const float* input, float* partials, float* result, int M) {
    __shared__ float s[256];
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    float value = -FLT_MAX;
    for (int i = tid; i < M; i += blockDim.x){
        value = fmaxf(partials[i], value);
    }
    s[tid] = value;
    __syncthreads();
    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            s[tid] = fmaxf(s[tid], s[tid + st]);
        }

        __syncthreads();
    }
    if (tid == 0){
        result[0] = s[0];
    }
}

extern "C" void solve(const float* input, float* result, int N) {
    int threads = 256;
    int blocks = (N + threads - 1) / threads;
    float neg_inf = -FLT_MAX;
    cudaMemcpy(result, &neg_inf, sizeof(float), cudaMemcpyHostToDevice);
    float* partials = nullptr;
    cudaMalloc(&partials, blocks * sizeof(float));
    
    block_max_kernel<<<blocks, threads>>>(input, partials, N);
    max_kernel<<<1, 256>>>(input, partials, result, blocks);
    cudaDeviceSynchronize();
    cudaFree(partials);
}
