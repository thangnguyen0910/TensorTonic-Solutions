#include <cuda_runtime.h>
#include <math.h>

__global__ void compute_rms_kernel(const float* input, double* rms_vals, int M, int N, float eps){
    __shared__ double s[256];
    int tid = threadIdx.x;
    int rowNum = blockIdx.x;

    if (rowNum >= M){
        return;
    }
    const float* row = input + (size_t)rowNum * N;
    double value = 0.0f;
    for (int j = tid; j < N; j += blockDim.x) {
        double v = row[j];
        value += v * v;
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
        double final_ans = (s[0] / N) + eps;
        rms_vals[rowNum] = 1 / sqrt(final_ans);
    }
}

__global__ void rms_norm_kernel(const float* input, double* rms_vals, const float* gamma, float* output, int M, int N, float eps) {
    int tid = threadIdx.x;
    int rowNum = blockIdx.x;
    if (rowNum >= M){
        return;
    }

    const float* row = input + (size_t)rowNum * N;
    float* out = output + (size_t)rowNum * N;
    double rms_value = rms_vals[rowNum];
    for (int j = tid; j < N; j += blockDim.x){
        out[j] = (row[j] * rms_value) * gamma[j];
    }
}

extern "C" void solve(const float* input, const float* gamma, float* output, int M, int N, float eps) {
    int threads = 256;
    dim3 blocks(M);
    double *rms_vals = nullptr;
    cudaMalloc(&rms_vals, M * sizeof(double));
    compute_rms_kernel<<<blocks, threads>>>(input, rms_vals, M, N, eps);
    rms_norm_kernel<<<blocks, threads>>>(input, rms_vals, gamma, output, M, N, eps);
    cudaDeviceSynchronize();
    cudaFree(rms_vals);
}