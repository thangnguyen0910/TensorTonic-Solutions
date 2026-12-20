#include <cuda_runtime.h>
#include <math.h>

__global__ void row_mean_kernel(const float* input, float* means, int M, int N){
    __shared__ float s[256];
    
    int tid = threadIdx.x;
    int rowNum = blockIdx.x;
    if (rowNum >= M){
        return;
    }
    const float* row = input + (size_t)rowNum * N;
    float value = 0;
    for (int j = tid; j < N; j += blockDim.x){
        value += row[j];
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
        means[rowNum] = s[0] / N;
    }
}

__global__ void row_var_kernel(const float* input, const float* means, float* vars, int M, int N){
    __shared__ float s[256];
    int tid = threadIdx.x;
    int rowNum = blockIdx.x;
    if (rowNum >= M){
        return;
    }
    const float* row = input + (size_t)rowNum * N;
    float mean_value = means[rowNum];
    float value = 0;
    for (int j = tid; j < N; j += blockDim.x){
        value += ((row[j] - mean_value) * (row[j] - mean_value));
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
        vars[rowNum] = s[0] / N;
    }
}

__global__ void layer_norm_kernel(const float* input, const float* gamma, const float* beta, float* output, int M, int N, float eps, const float* means, const float* vars) {
    int tid = threadIdx.x;
    int rowNum = blockIdx.x;
    if (rowNum >= M){
        return;
    }

    const float* row = input + (size_t)rowNum * N;
    float* out  = output + (size_t)rowNum * N;
    float mean_value = means[rowNum];
    float inv_std = rsqrtf(vars[rowNum] + eps);

    for (int j = tid; j < N; j += blockDim.x){
        out[j] = (row[j] - mean_value) * inv_std * gamma[j] + beta[j];
    }
}

extern "C" void solve(const float* input, const float* gamma, const float* beta, float* output, int M, int N, float eps) {
    int threads = 256;
    dim3 blocks(M);
    float *means = nullptr;
    float *vars = nullptr;

    cudaMalloc(&means, M * sizeof(float));
    cudaMalloc(&vars, M * sizeof(float));
    row_mean_kernel<<<blocks, threads>>>(input, means, M, N);
    row_var_kernel<<<blocks, threads>>>(input, means, vars, M, N);
    layer_norm_kernel<<<blocks, threads>>>(input, gamma, beta, output, M, N, eps, means, vars);
    cudaDeviceSynchronize();
    cudaFree(means);
    cudaFree(vars);
}
