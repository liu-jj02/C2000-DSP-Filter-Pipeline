# C2000-DSP-Filter-Pipeline

DSP 学习 W8 的 MATLAB 算法实验：构造 120 Hz 有用信号、420 Hz 干扰和白噪声，使用 FIR 低通滤波，再通过加窗 FFT 与 SNR 定量验证滤波效果。

## 实验目标

- 构造已知答案的含噪信号
- 按指标设计 FIR 低通
- 观察滤波前后时域与频域变化
- 计算滤波前后 SNR
- 把流程参数化、函数化，做到清空工作区后一键运行

## 实验参数

```text
fs        = 2000 Hz
T         = 0.5 s
N         = 1000
f_signal  = 120 Hz
f_interf  = 420 Hz
A_signal  = 1.0
A_interf  = 0.7
A_noise   = 0.2
seed      = 7
```

滤波器指标：

```text
通带边缘      = 150 Hz
阻带边缘      = 300 Hz
通带最大变化  = 0.5 dB
阻带最小衰减  = 60 dB
```

## 结果

| 项目 | 结果 |
|---|---:|
| FIR 阶数 | 30 |
| FIR 抽头数 | 31 |
| 群延迟 | 15 个采样点 / 7.5 ms |
| 120 Hz 峰值 | 0.9979 → 1.0081 |
| 420 Hz 峰值 | 0.7049 → 0.0011 |
| 420 Hz 幅度下降 | 56.4 dB |
| 滤波前 SNR | 2.38 dB |
| 滤波后 SNR | 18.58 dB |
| SNR 改善 | 16.20 dB |

## 文件说明

| 文件 | 作用 |
|---|---|
| `signal_build_demo.m` | 生成有用信号、干扰、白噪声与含噪输入 |
| `filter_time_demo.m` | 设计 FIR 并观察时域滤波前后 |
| `spectrum_snr_demo.m` | 计算 FFT、频谱和 SNR |
| `filter_pipeline.m` | 参数化、一键运行完整流程 |
| `calc_snr_db.m` | 用 signal 和 noise 计算 SNR 的独立函数 |

## 运行方法

1. 安装 MATLAB 与 Signal Processing Toolbox。
2. 确保 `my_spectrum.m` 已加入 MATLAB 路径。
3. 进入本目录。
4. 运行：

```matlab
filter_pipeline
```

`calc_snr_db.m` 是函数，不能单独点击运行，需要两个输入：

```matlab
snr_dB = calc_snr_db(signal, noise);
```

## 结果图

![MATLAB 命令行结果](results/matlab_console.png)

![滤波前后时域](results/filter_time.png)

![滤波前后 dB 频谱](results/filter_spectrum.png)

![SNR 对比](results/snr_bar.png)

## 关键注意

- 滤波后 SNR 必须分别过滤纯信号和纯噪声，不能直接使用总输出 `y`。
- 功率比与 SNR 使用 `10*log10`，频谱幅度使用 `20*log10`。
- `filter` 是可实时实现的因果滤波；`filtfilt` 使用未来样本，只适合离线分析。
- 前 `numel(b)` 个点包含滤波器启动暂态，计算稳态 SNR 时应跳过。
- `.mat` 数据可由脚本重新生成，本仓库不包含生成数据。