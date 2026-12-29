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
    if (totals != nullptr && tid == (THREADS - 1)){
        totals[blockIdx.x] = value;
    }
}

__global__ void add_offsets(int* output, const int* totals, int N){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (blockIdx.x > 0 && idx < N){
        output[idx] += totals[blockIdx.x - 1];
    }
}
// Step 1: Mark the value to keep 
__global__ void make_flags(const int* values, int* pos, int N){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < N){
        pos[idx] = (values[idx] > 0) ? 1 : 0; 
    }
}

void scan(const int* input, int* output, int N){
    int blocks = (N + THREADS - 1) / THREADS;
    if (blocks == 1){
        scan_blocks<<<1, THREADS>>>(input, output, nullptr, N);
        return;
    }
    int* totals;
    cudaMalloc(&totals, blocks * sizeof(int));
    scan_blocks<<<blocks, THREADS>>>(input, output, totals, N);
    scan(totals, totals, blocks);
    add_offsets<<<blocks, THREADS>>>(output, totals, N);
    cudaDeviceSynchronize();
    cudaFree(totals);
}

__global__ void stable_stream_compaction_kernel(const int* values, const int* pos, int* output, int N) {
    int count = 0;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < N){
        if (values[idx] > 0){
            output[pos[idx]] = values[idx];
        }
        if (idx == N - 1){
            output[0] = pos[idx];
        }
    }
}

extern "C" void solve(const int* values, int* output, int N) {
    cudaMemset(output, 0, (N + 1) * sizeof(int));
    if (N <= 0){
        return;
    }
    int blocks = (N + THREADS - 1) / THREADS;
    int* pos;
    cudaMalloc(&pos, N * sizeof(int));
    make_flags<<<blocks, THREADS>>>(values, pos, N);
    scan(pos, pos, N);
    
    
    stable_stream_compaction_kernel<<<blocks, THREADS>>>(values, pos, output, N);
    cudaDeviceSynchronize();
    cudaFree(pos);
}