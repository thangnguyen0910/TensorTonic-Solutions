#include <cuda_runtime.h>

#define TILE_DIM 16

__global__ void tiled_matmul_kernel(const float* A, const float* B, float* C, int M, int N, int K) {
    __shared__ float As[TILE_DIM][TILE_DIM];
    __shared__ float Bs[TILE_DIM][TILE_DIM];

    int tx = threadIdx.x;
    int ty = threadIdx.y;
    int col = blockIdx.x * TILE_DIM + threadIdx.x;
    int row = blockIdx.y * TILE_DIM + threadIdx.y;
    float value = 0;
    // slides along K cols
    for (int t = 0; t < K; t += TILE_DIM){
        int a_col = t + tx;
        int b_row = t + ty;
        float value_a = 0;
        float value_b = 0;
        if (row < M && a_col < K){
            value_a = A[row * K + a_col]; // read from HBM
        }
        if (b_row < K && col < N){
            value_b = B[b_row * N + col]; // read from HBM
        }
        As[ty][tx] = value_a;
        Bs[ty][tx] = value_b;
        __syncthreads();

        for (int k = 0; k < TILE_DIM; k++){
            value += As[ty][k] * Bs[k][tx];
        }
        __syncthreads();
    }
    if (row < M && col < N){
        C[row * N + col] = value;
    }
}

extern "C" void solve(const float* A, const float* B, float* C, int M, int N, int K) {
    dim3 threads(TILE_DIM, TILE_DIM);
    dim3 blocks((N + TILE_DIM - 1) / TILE_DIM, (M + TILE_DIM - 1) / TILE_DIM);
    tiled_matmul_kernel<<<blocks, threads>>>(A, B, C, M, N, K);
    cudaDeviceSynchronize();
}