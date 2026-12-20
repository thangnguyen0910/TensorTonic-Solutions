#include <cuda_runtime.h>
#include <float.h>

__device__ __forceinline__ bool compare(float v1, float v2, int i1, int i2){
    if (i1 < 0) return false; 
    if (i2 < 0) return true;

    return v1 > v2 || (v1 == v2 && i1 < i2);
}

__global__ void block_argmax_kernel(const float* input, float* block_vals, int* block_idxs, int N) {
    __shared__ float shared_values[256];
    __shared__ int shared_idxs[256];
    
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    float max_value = -FLT_MAX;
    int max_idx = -1;
    if (idx < N){
        max_value = input[idx];
        max_idx = idx;
    }
    shared_values[tid] = max_value;
    shared_idxs[tid] = max_idx;
    __syncthreads();
    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            bool check = compare(shared_values[tid + st], shared_values[tid], shared_idxs[tid + st], shared_idxs[tid]);
            if (check) {
                shared_values[tid] = shared_values[tid + st];
                shared_idxs[tid] = shared_idxs[tid + st];
            }   
        }
        __syncthreads();
    }
    if (tid == 0){
        block_vals[blockIdx.x] = shared_values[0];
        block_idxs[blockIdx.x] = shared_idxs[0];
    }
}

__global__ void argmax_finalize_kernel(const float* block_vals, const int* block_idxs, int* result, int num_blocks) {
    __shared__ float shared_values[256];
    __shared__ int shared_idxs[256];
    int tid = threadIdx.x;
    float max_value = -FLT_MAX;
    int max_idx = -1;
    for (int i = tid; i < num_blocks; i += blockDim.x){
        if (compare(block_vals[i], max_value, block_idxs[i], max_idx)) {
            max_value = block_vals[i];
            max_idx   = block_idxs[i];
        }
    }
    shared_values[tid] = max_value;
    shared_idxs[tid] = max_idx;
    __syncthreads();

    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            bool check = compare(shared_values[tid + st], shared_values[tid], shared_idxs[tid + st], shared_idxs[tid]);
            if (check) {
                shared_values[tid] = shared_values[tid + st];
                shared_idxs[tid] = shared_idxs[tid + st];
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

    block_argmax_kernel<<<blocks, threads>>>(input, block_vals, block_idxs, N);
    argmax_finalize_kernel<<<1, threads>>>(block_vals, block_idxs, result, blocks);
    cudaDeviceSynchronize();

    cudaFree(block_vals);
    cudaFree(block_idxs);
}
