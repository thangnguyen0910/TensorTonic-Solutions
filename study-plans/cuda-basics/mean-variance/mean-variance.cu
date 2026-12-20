#include <cuda_runtime.h>

__global__ void block_mean_kernel(const float* input, float* partials_mean, int N){
    __shared__ float s[256];
    
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    float value = 0;
    if (idx < N){
        value = input[idx] / N;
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
        partials_mean[blockIdx.x] = s[0];
    }
}

__global__ void combine_kernel(const float* input, float* partials, float* out, int M){
    __shared__ float s[256];
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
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
    if (tid == 0){
        out[0] = s[0];
    }
}

__global__ void block_variance_kernel(const float* input, float *mean_out, float* partials_vars, int N){
    __shared__ float s[256];
    
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    float value = 0;
    if (idx < N){
        value = ((input[idx] - (*mean_out)) * (input[idx] - (*mean_out)) ) / N;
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
        partials_vars[blockIdx.x] = s[0];
    }
}

extern "C" void solve(const float* input, float* mean_out, float* var_out, int N) {
    // You may add kernels or change the launches while keeping the solve signature.
    int threads = 256;
    int blocks = (N + threads - 1) / threads;
    cudaMemset(mean_out, 0, sizeof(float));
    cudaMemset(var_out, 0, sizeof(float));
    float* partials_mean = nullptr;
    float* partials_vars = nullptr;
    cudaMalloc(&partials_mean, blocks * sizeof(float));
    cudaMalloc(&partials_vars, blocks * sizeof(float));
    
    block_mean_kernel<<<blocks, threads>>>(input, partials_mean, N);
    combine_kernel<<<1, 256>>>(input, partials_mean, mean_out, blocks);
    block_variance_kernel<<<blocks, threads>>>(input, mean_out, partials_vars, N);
    combine_kernel<<<1, 256>>>(input, partials_vars, var_out, blocks);
    cudaDeviceSynchronize();
    cudaFree(partials_mean);
    cudaFree(partials_vars);
}
