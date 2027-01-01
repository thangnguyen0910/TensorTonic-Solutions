#include <cuda_runtime.h>

__global__ void kernel(const float* X, const float* bias, const float* residual, float* output,
                       int M, int N) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < M * N){
        int col = idx % N;
        float z = X[idx] + bias[col];
        float g = 0.5 * z * (1 + erff(z * rsqrtf(2)));
        output[idx] = g + residual[idx];
    }
}

extern "C" void solve(const float* X, const float* bias, const float* residual, float* output,
                      int M, int N) {
    int threads = 256;
    int blocks = (M * N + 255) / threads;
    kernel<<<blocks, threads>>>(X, bias, residual, output, M, N);
    cudaDeviceSynchronize();
}