#include <cuda_runtime.h>
#include <math.h>

__global__ void rms_norm_row_kernel(const float* input, double* rms_rows, int M, int N, float eps){
    __shared__ double s[256];
    int curRow = blockIdx.x;
    if (curRow >= M){
        return;
    }
    int tid = threadIdx.x;
    double value = 0;
    
    for (int j = tid; j < N; j += blockDim.x){
        int cur_idx = curRow * N + j;
        double x = input[cur_idx];
        value += (x * x);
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
        rms_rows[curRow] = rsqrt((s[0] / N) + eps);
    }
}
__global__ void rms_norm_kernel(const float* input, const float* gamma, float* output, int M, int N, double* rms_rows) {
    int curRow = blockIdx.x;
    if (curRow >= M){
        return;
    }
    int tid = threadIdx.x;
    
    for (int j = tid; j < N; j += blockDim.x){
        int cur_idx = curRow * N + j;
        output[cur_idx] = (input[cur_idx] * rms_rows[curRow]) * gamma[j];
    }
}

extern "C" void solve(const float* input, const float* gamma, float* output, int M, int N, float eps) {
    int threads = 256;
    dim3 blocks(M);
    double* rms_rows = nullptr;
    cudaMalloc(&rms_rows, M * sizeof(double));
    rms_norm_row_kernel<<<blocks, threads>>>(input, rms_rows, M, N, eps);
    rms_norm_kernel<<<blocks, threads>>>(input, gamma, output, M, N, rms_rows);
    cudaDeviceSynchronize();
    cudaFree(rms_rows);
}