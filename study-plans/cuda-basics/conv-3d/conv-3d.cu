#include <cuda_runtime.h>

__global__ void conv3d_kernel(const float* input, const float* kernel, float* output, int D, int H, int W, int kD, int kH, int kW) {
    int curW = blockIdx.x * blockDim.x + threadIdx.x;
    int curH = blockIdx.y * blockDim.y + threadIdx.y;
    int curD = blockIdx.z * blockDim.z + threadIdx.z;

    int outW = W - kW + 1;
    int outH = H - kH + 1;
    int outD = D - kD + 1;

    if (curW < outW && curH < outH && curD < outD){
        int idx = curD * outH * outW + curH * outW + curW;
        float value = 0;
        for (int a = 0; a < kD; a++){
            for (int b = 0; b < kH; b++){
                for (int c = 0; c < kW; c ++){
                    int inputIdx = (curD + a) * H * W + (curH + b) * W + curW + c;
                    int kernelIdx = a * kH * kW + b * kW + c;
                    value += input[inputIdx] * kernel[kernelIdx];
                }
            }
        }
        output[idx] = value;
    }
}

extern "C" void solve(const float* input, const float* kernel, float* output, int D, int H, int W, int kD, int kH, int kW) {
    int outD = D - kD + 1;
    int outH = H - kH + 1;
    int outW = W - kW + 1;
    dim3 threads(8, 8, 8);
    dim3 blocks((outW + 7) / 8, (outH + 7) / 8, (outD + 7) / 8);
    conv3d_kernel<<<blocks, threads>>>(input, kernel, output, D, H, W, kD, kH, kW);
    cudaDeviceSynchronize();
}
