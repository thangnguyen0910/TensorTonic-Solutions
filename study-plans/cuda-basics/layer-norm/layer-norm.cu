#include <cuda_runtime.h>
#include <math.h>

__global__ void mean_kernel(const float* input, float* mean_rows, int M, int N){
    __shared__ float s[256];
    int curRow = blockIdx.x;
    if (curRow >= M){
        return;
    }
    int tid = threadIdx.x;
    float value = 0;
    for (int j = tid; j < N; j += blockDim.x){
        int idx = curRow * N + j;
        value += (input[idx] / N);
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
        mean_rows[curRow] = s[0];
    }
}

__global__ void variance_kernel(const float* input, float* mean_rows, double* variance_rows, int M, int N){
    __shared__ double s[256];
    int curRow = blockIdx.x;
    if (curRow >= M){
        return;
    }
    int tid = threadIdx.x;
    float value = 0;
    for (int j = tid; j < N; j += blockDim.x){
        int idx = curRow * N + j;
        double x = input[idx] - mean_rows[curRow];
        value += (x * x);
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
        variance_rows[curRow] = s[0] / N;
    }
}

__global__ void layer_norm_kernel(const float* input, const float* gamma, const float* beta, float* output, int M, int N, float eps, float* mean_rows, double* variance_row) {
    int curRow = blockIdx.x;
    if (curRow >= M){
        return;
    }
    int tid = threadIdx.x;
    
    for (int j = tid; j < N; j += blockDim.x){
        int idx = curRow * N + j;
        float inv_denom = rsqrt(variance_row[curRow] + eps);
        output[idx] = (input[idx] - mean_rows[curRow]) * inv_denom * gamma[j] + beta[j];  
    }
}

extern "C" void solve(const float* input, const float* gamma, const float* beta, float* output, int M, int N, float eps) {
    int threads = 256;
    dim3 blocks(M);
    float* mean_rows = nullptr;
    double* variance_rows = nullptr;
    cudaMalloc(&mean_rows, M * sizeof(float));
    cudaMalloc(&variance_rows, M * sizeof(double));

    mean_kernel<<<blocks, threads>>>(input, mean_rows, M, N);
    variance_kernel<<<blocks, threads>>>(input, mean_rows, variance_rows, M, N);
    layer_norm_kernel<<<blocks, threads>>>(input, gamma, beta, output, M, N, eps, mean_rows, variance_rows);
    cudaDeviceSynchronize();
    cudaFree(mean_rows);
    cudaFree(variance_rows);
}
