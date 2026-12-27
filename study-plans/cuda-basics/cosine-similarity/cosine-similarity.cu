#include <cuda_runtime.h>
#include <math.h>

constexpr int THREADS = 256;

__global__ void cosine_partials_kernel(const float* A, const float* B, double* scratch, int N) {
    __shared__ double dot_prod_partials[THREADS];
    __shared__ double a_squared_partials[THREADS];
    __shared__ double b_squared_partials[THREADS];
    
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    double dot_prod = 0;
    double a_squared = 0;
    double b_squared = 0;
    for (int i = idx; i < N; i += blockDim.x * gridDim.x){
        double a = A[idx];
        double b = B[idx];
        dot_prod += a * b;
        a_squared += a * a;
        b_squared += b * b;
    }
        
    dot_prod_partials[tid] = dot_prod;
    a_squared_partials[tid] = a_squared;
    b_squared_partials[tid] = b_squared;
    __syncthreads();
    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            dot_prod_partials[tid] += dot_prod_partials[tid + st];
            a_squared_partials[tid] += a_squared_partials[tid + st];
            b_squared_partials[tid] += b_squared_partials[tid + st];
        }
        __syncthreads();
    }
    if (tid == 0){
        scratch[3 * blockIdx.x + 0] = dot_prod_partials[0];
        scratch[3 * blockIdx.x + 1] = a_squared_partials[0];
        scratch[3 * blockIdx.x + 2] = b_squared_partials[0];   
    }
}

__global__ void cosine_finalize_kernel(const double* scratch, float* result, int blocks) {
    __shared__ double dot_prod_partials[THREADS];
    __shared__ double a_squared_partials[THREADS];
    __shared__ double b_squared_partials[THREADS];

    int tid = threadIdx.x;
    double dot_prod = 0;
    double a_squared = 0;
    double b_squared = 0;

    for (int i = tid; i < blocks; i += blockDim.x){
        dot_prod += scratch[3 * i + 0];
        a_squared += scratch[3 * i + 1];
        b_squared += scratch[3 * i + 2];
    }
    dot_prod_partials[tid] = dot_prod;
    a_squared_partials[tid] = a_squared;
    b_squared_partials[tid] = b_squared;
    __syncthreads();
    
    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            dot_prod_partials[tid] += dot_prod_partials[tid + st];
            a_squared_partials[tid] += a_squared_partials[tid + st];
            b_squared_partials[tid] += b_squared_partials[tid + st];
        }
        __syncthreads();
    }
    if (tid == 0){
        result[0] = dot_prod_partials[0] / (sqrt(a_squared_partials[0]) * sqrt(b_squared_partials[0]));
    }
}

extern "C" void solve(const float* A, const float* B, float* result, int N) {
    int threads = THREADS;
    int blocks = (N + threads - 1) / threads;
    if (blocks > 1024) blocks = 1024;

    double* scratch;
    cudaMalloc(&scratch, 3 * blocks * sizeof(double));
    cosine_partials_kernel<<<blocks, threads>>>(A, B, scratch, N);
    cosine_finalize_kernel<<<1, 1>>>(scratch, result, blocks);
    cudaDeviceSynchronize();
    cudaFree(scratch);
}
