#include <cuda_runtime.h>
#include <math.h>
#include <float.h>

__global__ void cross_entropy_row_kernel(const float* logits, const int* target, float* loss, int B, int C) {
    __shared__ float partial_sum[256];
    __shared__ float partial_max[256];
    int rowNum = blockIdx.x;
    if (rowNum >= B){
        return;
    }

    int tid = threadIdx.x;
    float max_value = -FLT_MAX;
    float sum_value = 0;
    const float* row = logits + rowNum * C;
    
    for (int i = tid; i < C; i += blockDim.x){
        if (row[i] > max_value){
            sum_value = sum_value * expf(max_value - row[i]) + 1; 
            max_value = row[i];
        } else {
            sum_value += expf(row[i] - max_value);
        }
    }
    partial_sum[tid] = sum_value;
    partial_max[tid] = max_value;
    __syncthreads();

    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            float cur_max_value = partial_max[tid];
            float other_max_value = partial_max[tid + st];
            float cur_sum_value = partial_sum[tid];
            float other_sum_value = partial_sum[tid + st];

            float new_max = fmaxf(cur_max_value, other_max_value);
            float new_sum = cur_sum_value * expf(cur_max_value - new_max) + other_sum_value * expf(other_max_value - new_max);

            partial_max[tid] = new_max;
            partial_sum[tid] = new_sum;
        }
        __syncthreads();
    }

    if (tid == 0){
        int idx = target[rowNum];
        atomicAdd(loss, logf(partial_sum[0]) + partial_max[0] - row[idx]);
    }
}

__global__ void cross_entropy_finalize_kernel(float* loss, int B) {
    loss[0] = loss[0] / B;
}

extern "C" void solve(const float* logits, const int* target, float* loss, int B, int C) {
    cudaMemset(loss, 0, sizeof(float));

    int threads = 256;
    dim3 blocks(B);
    cross_entropy_row_kernel<<<blocks, threads>>>(logits, target, loss, B, C);
    cross_entropy_finalize_kernel<<<1, 1>>>(loss, B);
    cudaDeviceSynchronize();
}