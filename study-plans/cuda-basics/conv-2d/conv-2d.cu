#include <cuda_runtime.h>

__global__ void conv2d_kernel(const float* input, const float* kernel, float* output, int H, int W, int kH, int kW) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;

    int outRow = H - kH + 1;
    int outCol = W - kW + 1; 

    if (row < outRow && col < outCol) {
        int outputIdx = row * outCol + col;
        float value = 0;
        for (int a = 0; a < kH; a++){
            for (int b = 0; b < kW; b++){
                value += input[(row + a) * W + col + b] * kernel[a * kW + b];
            }
        }
        output[outputIdx] = value;
    }
}

extern "C" void solve(const float* input, const float* kernel, float* output, int H, int W, int kH, int kW) {
    int outH = H - kH + 1;
    int outW = W - kW + 1;
    dim3 threads(16, 16);
    dim3 blocks((outW + 15) / 16, (outH + 15) / 16);
    conv2d_kernel<<<blocks, threads>>>(input, kernel, output, H, W, kH, kW);
    cudaDeviceSynchronize();
}
