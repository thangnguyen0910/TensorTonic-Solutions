#include <cuda_runtime.h>

__global__ void mean_kernel(const float* input, float* mean_out, int N){
    __shared__ float s[256];
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int tid = threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    float value = 0;
    for (int i = idx; i < N; i += stride){
        value += (input[i]/ N);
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
        mean_out[0] = s[0];
    }
}
__global__ void mean_variance_kernel(const float* input, float* mean_out, float* var_out, int N) {
    __shared__ float s[256];
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int tid = threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    float value = 0;
    for (int i = idx; i < N; i += stride){
        value += ((input[i] - (*mean_out)) * (input[i] - (*mean_out))) / N;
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
        var_out[0] = s[0];
    }
}

extern "C" void solve(const float* input, float* mean_out, float* var_out, int N) {
    // You may add kernels or change the launches while keeping the solve signature.
    int threads = 256;
    int blocks = (N + threads - 1) / threads;
    cudaMemset(mean_out, 0, sizeof(float));
    cudaMemset(var_out, 0, sizeof(float));
    mean_kernel<<<1, threads>>>(input, mean_out, N);
    mean_variance_kernel<<<1, threads>>>(input, mean_out, var_out, N);
    cudaDeviceSynchronize();
}
