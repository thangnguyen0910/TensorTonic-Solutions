#include <cuda_runtime.h>
#include <float.h>

__global__ void block_argmin_kernel(const float* input, float* block_vals, int* block_idxs, int N) {
    __shared__ float shared_values[256];
    __shared__ float shared_idxs[256];

    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    float min_value = FLT_MAX;
    int min_idx = FLT_MAX;
    if (idx < N){
        min_value = input[idx];
        min_idx = idx;
    }

    shared_values[tid] = min_value;
    shared_idxs[tid] = min_idx;
    __syncthreads();

    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            if (shared_values[tid] > shared_values[tid + st]){
                shared_values[tid] = shared_values[tid + st];
                shared_idxs[tid] = shared_idxs[tid + st];
            } else if (shared_values[tid] == shared_values[tid + st]) {
                shared_idxs[tid] = fminf(shared_idxs[tid], shared_idxs[tid + st]);
            }
        }
        __syncthreads();
    }

    if (tid == 0){
        block_vals[blockIdx.x] = shared_values[0];
        block_idxs[blockIdx.x] = shared_idxs[0];
    }
    
}

__global__ void argmin_finalize_kernel(const float* block_vals, const int* block_idxs, int* result, int num_blocks) {
    __shared__ float shared_values[256];
    __shared__ float shared_idxs[256];
    int tid = threadIdx.x;
    float min_value = FLT_MAX;
    int min_idx = FLT_MAX;
    
    for (int i = tid; i < num_blocks; i += blockDim.x){
        if (min_value > block_vals[i]){
            min_value = block_vals[i];
            min_idx = block_idxs[i];
        } else if (min_value == block_vals[i]){
            min_idx = fminf(min_idx, block_idxs[i]);
        }
    }
    shared_values[tid] = min_value;
    shared_idxs[tid] = min_idx;
    __syncthreads();

    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            if (shared_values[tid] > shared_values[tid + st]){
                shared_values[tid] = shared_values[tid + st];
                shared_idxs[tid] = shared_idxs[tid + st];
            } else if (shared_values[tid] == shared_values[tid + st]) {
                shared_idxs[tid] = fminf(shared_idxs[tid], shared_idxs[tid + st]);
            }
        }
        __syncthreads();
    }

    if (tid == 0){
        result[0] = shared_idxs[0];
    }
}

extern "C" void solve(const float* input, int* result, int N) {
    int threads = 256;
    int blocks = (N + threads - 1) / threads;

    float* block_vals = nullptr;
    int* block_idxs = nullptr;
    cudaMalloc(&block_vals, blocks * sizeof(float));
    cudaMalloc(&block_idxs, blocks * sizeof(int));

    block_argmin_kernel<<<blocks, threads>>>(input, block_vals, block_idxs, N);
    argmin_finalize_kernel<<<1, threads>>>(block_vals, block_idxs, result, blocks);
    cudaDeviceSynchronize();

    cudaFree(block_vals);
    cudaFree(block_idxs);
}
