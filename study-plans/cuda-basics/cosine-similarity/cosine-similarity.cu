#include <cuda_runtime.h>
#include <math.h>

__global__ void cosine_partials_kernel(const float* A, const float* B, double* scratch, int N) {
    __shared__ double dot_prod_partials[256];
    __shared__ double A_square_partials[256];
    __shared__ double B_square_partials[256];

    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int tid = threadIdx.x;
    int stride = blockDim.x * gridDim.x;
    double value_dot = 0;
    double value_squared_a = 0;
    double value_squared_b = 0;
    for (int i = idx; i < N; i += stride){
        double input_a = A[i];
        double input_b = B[i];
        value_dot += input_a * input_b;
        value_squared_a += input_a * input_a;
        value_squared_b += input_b * input_b;
    }
    dot_prod_partials[tid] = value_dot;
    A_square_partials[tid] = value_squared_a;
    B_square_partials[tid] = value_squared_b;
    __syncthreads();

    for (int st = blockDim.x >> 1; st > 0; st >>= 1){
        if (tid < st){
            dot_prod_partials[tid] += dot_prod_partials[tid + st];
            A_square_partials[tid] += A_square_partials[tid + st];
            B_square_partials[tid] += B_square_partials[tid + st];
        }
        __syncthreads();
    }

    if (tid == 0){
        scratch[3 * blockIdx.x] = dot_prod_partials[0];
        scratch[3 * blockIdx.x + 1] = A_square_partials[0];
        scratch[3 * blockIdx.x + 2] = B_square_partials[0];
    }
}

__global__ void cosine_finalize_kernel(const double* scratch, float* result, int blocks) {
    double numerator = 0;
    double squared_a = 0;
    double squared_b = 0;

    for (int i = 0; i< blocks; i++){
        numerator += scratch[3 * i];
        squared_a += scratch[3 * i + 1];
        squared_b += scratch[3 * i + 2];
    }
    result[0] = static_cast<float>(numerator / (sqrt(squared_a) * sqrt(squared_b)));
}

extern "C" void solve(const float* A, const float* B, float* result, int N) {
    int threads = 256;
    int blocks = (N + threads - 1) / threads;
    if (blocks > 1024) blocks = 1024;

    double* scratch;
    cudaMalloc(&scratch, 3 * blocks * sizeof(double));
    cosine_partials_kernel<<<blocks, threads>>>(A, B, scratch, N);
    cosine_finalize_kernel<<<1, 1>>>(scratch, result, blocks);
    cudaDeviceSynchronize();
    cudaFree(scratch);
}
