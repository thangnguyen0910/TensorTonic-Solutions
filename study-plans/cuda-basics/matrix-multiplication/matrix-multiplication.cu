#include <cuda_runtime.h>

// __global__ void matmul_kernel(const float* A, const float* B, float* C, int M, int N, int K) {
//     int col = blockDim.x * blockIdx.x + threadIdx.x;
//     int row = blockDim.y * blockIdx.y + threadIdx.y;

//     if (row < M && col < N){
//         float value = 0;
//         for (int k = 0; k < K; k++){
//             int idx_a = row * K + k;
//             int idx_b = k * N + col;
//             value += A[idx_a] * B[idx_b]; 
//             problem: threads read A[idx_a] from HBM N times, and 
                // threads read B[idx_b] from HBM M times
//         }
//         int idx_c = row * N + col;
//         C[idx_c] = value;
//     }
// }

constexpr int TILE = 32;
__global__ void matmul_kernel(const float* A, const float* B, float* C, int M, int N, int K) {
    __shared__ float As[TILE][TILE];
    __shared__ float Bs[TILE][TILE];

    int tx = threadIdx.x;
    int ty = threadIdx.y;
    int col = blockIdx.x * TILE + tx;
    int row = blockIdx.y * TILE + ty;
    float value = 0.0f;

    // slides the TILE-wide window along K
    for (int t = 0; t < K; t += TILE){
        // each thread loads 1 element of each TILE (HBM -> SRAM)
        int a_col = t + tx;
        int b_row = t + ty;
        As[ty][tx] = (row < M && a_col < K) ? A[(size_t)row * K + a_col] : 0.0f;
        Bs[ty][tx] = (b_row < K && col < N) ? B[(size_t)b_row * N + col] : 0.0f;
        __syncthreads();

        for (int k = 0; k < TILE; k++) {
            value += As[ty][k] * Bs[k][tx];
        }
        __syncthreads();
    }

    if (row < M && col < N){
        C[(size_t)row * N + col] = value;
    }
}

extern "C" void solve(const float* A, const float* B, float* C, int M, int N, int K) {
    dim3 threads(TILE, TILE);
    dim3 blocks((N + TILE - 1) / TILE, (M + TILE - 1) / TILE);
    matmul_kernel<<<blocks, threads>>>(A, B, C, M, N, K);
    cudaDeviceSynchronize();
}
