#include <cuda_runtime.h>

#define TILE 8   // 8×8×8 = 512 threads per block (max is 1024)

__global__ void conv3d_kernel(const float* __restrict__ input, const float* __restrict__ kernel,
                              float* __restrict__ output,
                              int D, int H, int W, int kD, int kH, int kW) {
    int tD = TILE + kD - 1;
    int tH = TILE + kH - 1;
    int tW = TILE + kW - 1;

    int startW = blockIdx.x * TILE;   // x → W (contiguous)
    int startH = blockIdx.y * TILE;   // y → H
    int startD = blockIdx.z * TILE;   // z → D

    extern __shared__ float tiles[];
    for (int d = threadIdx.z; d < tD; d += TILE)
        for (int h = threadIdx.y; h < tH; h += TILE)
            for (int w = threadIdx.x; w < tW; w += TILE) {
                int gd = startD + d, gh = startH + h, gw = startW + w;
                tiles[(d * tH + h) * tW + w] =
                    (gd < D && gh < H && gw < W) ? input[(gd * H + gh) * W + gw] : 0.0f;
            }
    __syncthreads();

    int outD = D - kD + 1, outH = H - kH + 1, outW = W - kW + 1;
    int od = startD + threadIdx.z;
    int oh = startH + threadIdx.y;
    int ow = startW + threadIdx.x;

    if (od < outD && oh < outH && ow < outW) {
        float sum = 0.0f;
        for (int a = 0; a < kD; a++)
            for (int b = 0; b < kH; b++)
                for (int c = 0; c < kW; c++)
                    sum += tiles[((threadIdx.z + a) * tH + (threadIdx.y + b)) * tW + (threadIdx.x + c)]
                         * kernel[(a * kH + b) * kW + c];
        output[(od * outH + oh) * outW + ow] = sum;
    }
}

extern "C" void solve(const float* input, const float* kernel, float* output,
                      int D, int H, int W, int kD, int kH, int kW) {
    int outD = D - kD + 1, outH = H - kH + 1, outW = W - kW + 1;
    dim3 threads(TILE, TILE, TILE);
    dim3 blocks((outW + TILE - 1) / TILE, (outH + TILE - 1) / TILE, (outD + TILE - 1) / TILE);
    size_t smemBytes = (size_t)(TILE + kD - 1) * (TILE + kH - 1) * (TILE + kW - 1) * sizeof(float);
    conv3d_kernel<<<blocks, threads, smemBytes>>>(input, kernel, output, D, H, W, kD, kH, kW);
    cudaDeviceSynchronize();
}