#include <cuda_runtime.h>

__global__ void conv1d_kernel(const float* input, const float* kernel, float* output, int N, int kN) {
    int tileLen = blockDim.x + kN - 1;
    int start = blockIdx.x * blockDim.x;
    int outN = N - kN + 1;
    extern __shared__ float partial_data[];

    // each threads load the window from HBM -> SRAM 
    for (int i = threadIdx.x; i < tileLen; i += blockDim.x){
        int g = start + i;
        partial_data[i] = (g < N) ? input[g] : 0.0f;
    }
    __syncthreads();

    int idx = start + threadIdx.x;
    if (idx < outN){
        float value = 0;
        for (int a = 0; a < kN; a++){
            value += partial_data[threadIdx.x + a] * kernel[a]; // read from SRAM
        }
        output[idx] = value;
    }
    
}

extern "C" void solve(const float* input, const float* kernel, float* output, int N, int kN) {
    int outN = N - kN + 1;
    if (outN <= 0){
        return;
    }
    int threads = 256;
    dim3 blocks((outN + 255) / 256);
    size_t smem = (threads + kN - 1) * sizeof(float);  
    
    conv1d_kernel<<<blocks, threads, smem>>>(input, kernel, output, N, kN);
    cudaDeviceSynchronize();
}
