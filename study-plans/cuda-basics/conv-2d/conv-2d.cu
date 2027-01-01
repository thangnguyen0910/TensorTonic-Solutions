#include <cuda_runtime.h>

#define TILE_H 16
#define TILE_W 16

__global__ void conv2d_kernel(const float* input, const float* kernel, float* output, int H, int W, int kH, int kW) {
    int tileW = TILE_W + kW - 1;
    int tileH = TILE_H + kH - 1;
    int row0 = blockIdx.y * TILE_H;
    int col0 = blockIdx.x * TILE_W;
    extern __shared__ float tiles[];
    
    for (int r = threadIdx.y; r < tileH; r += TILE_H){
        for (int c = threadIdx.x; c < tileW; c += TILE_W){
            int cur_row = row0 + r;
            int cur_col = col0 + c;
            
            tiles[r * tileW + c] = (cur_row < H && cur_col < W) ? input[cur_row * W + cur_col] : 0;
        }
    }
    __syncthreads();
    int row = row0 + threadIdx.y;
    int col = col0 + threadIdx.x;
    
    if (row < H - kH + 1 && col < W - kW + 1){
        float value = 0;
        for (int a = 0; a < kH; a++){
            for (int b = 0; b < kW; b++){
                value += tiles[(threadIdx.y + a) * tileW + threadIdx.x + b] * kernel[a * kW + b];
            }
        }
        output[row * (W - kW + 1) + col] = value;
    }
}

extern "C" void solve(const float* input, const float* kernel, float* output, int H, int W, int kH, int kW) {
    int outH = H - kH + 1;
    int outW = W - kW + 1;
    dim3 threads(TILE_H, TILE_W);
    dim3 blocks((outW + TILE_W - 1) / TILE_W, (outH + TILE_H - 1) / TILE_H);
    size_t smemBytes = (TILE_H + kH - 1) * (TILE_W + kW - 1) * sizeof(float);

    conv2d_kernel<<<blocks, threads, smemBytes>>>(input, kernel, output, H, W, kH, kW);
    cudaDeviceSynchronize();
}
