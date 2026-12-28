#include <cuda_runtime.h>

constexpr int MAX_BLOCKS = 1024;

__global__ void gemv_kernel(const float* A, const float* x, float* y, int M, int N) {
    int start_row = blockIdx.x * blockDim.x + threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    
    for (int row = start_row; row < M; row += stride){
        if (row < M){
            float value = 0;
            for (int col = 0; col < N; col++){
                value += A[row * N + col] * x[col];
            }
            y[row] = value;
        }
    }
}

extern "C" void solve(const float* A, const float* x, float* y, int M, int N) {
    dim3 threads(256);
    dim3 blocks((M + 255) / 256);
    if (blocks.x > MAX_BLOCKS){
        blocks.x = MAX_BLOCKS;
    }
    gemv_kernel<<<blocks, threads>>>(A, x, y, M, N);
    cudaDeviceSynchronize();
}
