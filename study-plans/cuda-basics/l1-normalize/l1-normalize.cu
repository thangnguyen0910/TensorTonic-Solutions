#include <cuda_runtime.h>
#include <math.h>

constexpr int MAX_BLOCKS = 1024;
constexpr int THREADS = 256;

__global__ void reduce_abs_sum(const float* input, double* sumv, int N) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int tid = threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    __shared__ double s[THREADS];
    double value = 0;
    for (int i = idx; i < N; i += stride){
        value += fabs(input[i]);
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
        sumv[0] = s[0];
    }
}

__global__ void divide_by_scalar(const float* input, float* output, const double* sumv, int N) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    for (int i = idx; i < N; i += stride){
        output[i] = input[i] / (*sumv);
    }
}

extern "C" void solve(const float* input, float* output, int N) {
    double* d_sum;
    cudaMalloc(&d_sum, sizeof(double));
    cudaMemset(d_sum, 0, sizeof(double));

    int threads = 256;
    int blocks = (N + threads - 1) / threads;
    if (blocks > MAX_BLOCKS){
        blocks = MAX_BLOCKS;
    }
    reduce_abs_sum<<<1, threads>>>(input, d_sum, N);
    divide_by_scalar<<<blocks, threads>>>(input, output, d_sum, N);

    cudaDeviceSynchronize();
    cudaFree(d_sum);
}
