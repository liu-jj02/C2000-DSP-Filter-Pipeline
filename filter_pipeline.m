function filter_pipeline()

clear; close all; clc;

%% =========================================================
% 1. 所有可调参数集中在这里
% =========================================================

fs        = 2000;
T         = 0.5;

f_signal  = 120;
f_interf  = 420;

A_signal  = 1.0;
A_interf  = 0.7;
A_noise   = 0.2;

seed      = 7;

passHz     = 150;
stopHz     = 300;
passRipple = 0.5;
stopAtten  = 60;

%% =========================================================
% 2. 基本检查
% =========================================================

assert(f_signal < fs/2, ...
    '有用信号必须低于 Nyquist 频率');

assert(f_interf < fs/2, ...
    '干扰频率必须低于 Nyquist 频率');

assert(f_signal < passHz, ...
    '有用信号必须落在通带内');

assert(f_interf > stopHz, ...
    '干扰频率必须落在阻带内');

assert(passHz < stopHz, ...
    '通带边缘必须低于阻带边缘');

%% =========================================================
% 3. 生成时间和测试信号
% =========================================================

N = round(T*fs);
t = (0:N-1)/fs;

rng(seed);

x_clean  = A_signal * sin(2*pi*f_signal*t);
x_interf = A_interf * sin(2*pi*f_interf*t);
x_noise  = A_noise  * randn(size(t));

x_noisy = x_clean + x_interf + x_noise;

fprintf('采样点数 N = %d\n', N);
fprintf('采样率 fs = %.1f Hz\n', fs);

%% =========================================================
% 4. 按指标设计 FIR 低通
% =========================================================

dFir = designfilt('lowpassfir', ...
    'PassbandFrequency', passHz, ...
    'StopbandFrequency', stopHz, ...
    'PassbandRipple', passRipple, ...
    'StopbandAttenuation', stopAtten, ...
    'SampleRate', fs);

b = dFir.Coefficients;
a = 1;

order = numel(b) - 1;

fprintf('FIR 阶数 = %d\n', order);
fprintf('FIR 抽头数 = %d\n', numel(b));

%% =========================================================
% 5. 滤波
% =========================================================

y = filter(b, a, x_noisy);

gd = grpdelay(b, a, 2048, fs);

fprintf('理论群延迟 = %.2f 个采样点\n', mean(gd));
fprintf('折合时间 = %.2f ms\n', mean(gd)/fs*1000);

%% =========================================================
% 6. 频谱
% =========================================================

[f, A_before] = my_spectrum(x_noisy, fs);
[~, A_after]  = my_spectrum(y, fs);

idx120 = abs(f - f_signal) <= 5;
idx420 = abs(f - f_interf) <= 5;

peak120_before = max(A_before(idx120));
peak120_after  = max(A_after(idx120));

peak420_before = max(A_before(idx420));
peak420_after  = max(A_after(idx420));

fprintf('\n有用信号 %.1f Hz 峰值：%.4f -> %.4f\n', ...
    f_signal, peak120_before, peak120_after);

fprintf('干扰 %.1f Hz 峰值：%.4f -> %.4f\n', ...
    f_interf, peak420_before, peak420_after);

fprintf('干扰幅度下降 = %.1f dB\n', ...
    20*log10(peak420_before/peak420_after));

%% =========================================================
% 7. SNR
% =========================================================

noise_before = x_noisy - x_clean;

%% 滤波有启动过渡，前后 SNR 使用相同区间
skip = numel(b);
idx  = (skip+1):N;

snr_before = calc_snr_db( ...
    x_clean(idx), ...
    noise_before(idx));

y_signal = filter(b, a, x_clean);
y_noise  = filter(b, a, noise_before);

snr_after = calc_snr_db( ...
    y_signal(idx), ...
    y_noise(idx));


snr_gain = snr_after - snr_before;

fprintf('\n滤波前 SNR = %.2f dB\n', snr_before);
fprintf('滤波后 SNR = %.2f dB\n', snr_after);
fprintf('SNR 改善   = %.2f dB\n', snr_gain);

assert(snr_gain > 0, ...
    '滤波后 SNR 应高于滤波前');

%% =========================================================
% 8. 图 1：时域
% =========================================================

figure(1);

plot(t, x_noisy, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 0.8);
hold on;

plot(t, y, ...
    'Color', [0 0.35 0.85], ...
    'LineWidth', 1.4);

xlabel('时间（s）');
ylabel('幅值');
legend('滤波前', '滤波后', 'Location', 'best');
title('完整流水线：时域滤波前后');
grid on;

%% =========================================================
% 9. 图 2：dB 频谱
% =========================================================

figure(2);

plot(f, 20*log10(A_before + eps), 'LineWidth', 1.0);
hold on;
plot(f, 20*log10(A_after  + eps), 'LineWidth', 1.4);

xline(f_signal, 'k:');
xline(f_interf, 'k:');

xlabel('频率（Hz）');
ylabel('幅度（dB）');
legend('滤波前', '滤波后', 'Location', 'best');
title('完整流水线：滤波前后 dB 频谱');
xlim([0 min(700, fs/2)]);
ylim([-120 5]);
grid on;

%% =========================================================
% 10. 图 3：SNR
% =========================================================

figure(3);

bar([snr_before, snr_after], 0.55);
set(gca, 'XTickLabel', {'滤波前', '滤波后'});
ylabel('SNR（dB）');
title(sprintf('完整流水线：SNR 改善 %.2f dB', snr_gain));
grid on;

%% =========================================================
% 11. 保存结果
% =========================================================

save('W8_pipeline_result.mat', ...
     'fs', 'T', 't', ...
     'x_clean', 'x_interf', 'x_noise', 'x_noisy', ...
     'b', 'a', 'y', ...
     'snr_before', 'snr_after', 'snr_gain');
end