#include <cuda_runtime.h>

constexpr int THREADS = 256;
__global__ void scan_blocks(const int* input, int* output, int* totals, int N){
    __shared__ int s[THREADS];
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;

    int value = (idx < N) ? input[idx] : 0;
    for (int offset = 1; offset < THREADS; offset <<= 1){
        s[tid] = value;
        __syncthreads();
        if (tid >= offset){
            value += s[tid - offset];
        }
        __syncthreads();
    }
    if (idx < N){
        output[idx] = value;
    }
    if (totals != nullptr && tid == THREADS - 1){
        totals[blockIdx.x] = value;
    }
}

__global__ void add_offsets(int* output, const int* totals, int N){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (blockIdx.x > 0 && idx < N){
        output[idx] += totals[blockIdx.x - 1];
    }
}

void compute_prefix_sum(const int* input, int* output, int N) {
    int blocks = (N + THREADS - 1) / THREADS;
    if (blocks == 1){
        scan_blocks<<<1, THREADS>>>(input, output, nullptr, N);
        return;
    }

    int* totals;
    cudaMalloc(&totals, blocks * sizeof(int));
    scan_blocks<<<blocks, THREADS>>>(input, output, totals, N);
    compute_prefix_sum(totals, totals, blocks);
    add_offsets<<<blocks, THREADS>>>(output, totals, N);
    cudaDeviceSynchronize();
    cudaFree(totals);
}

extern "C" void solve(const int* input, int* output, int N) {
    if (N <= 0){
        return;
    }
    compute_prefix_sum(input, output, N);
    cudaDeviceSynchronize();
}