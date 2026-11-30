clear; close all; clc;

%% 1. 载入 Day 2 的滤波结果
load('W8_day2_filtered.mat');

fprintf('载入成功：%d 个采样点\n', numel(x_noisy));
fprintf('采样率 fs = %.1f Hz\n', fs);

%% 2. 计算滤波前后单边幅度谱
[f, A_before] = my_spectrum(x_noisy, fs);
[~, A_after]  = my_spectrum(y, fs);

%% 3. 读取 120 Hz 和 420 Hz 附近峰值
idx120 = abs(f - 120) <= 5;
idx420 = abs(f - 420) <= 5;

peak120_before = max(A_before(idx120));
peak120_after  = max(A_after(idx120));

peak420_before = max(A_before(idx420));
peak420_after  = max(A_after(idx420));

fprintf('\n120 Hz 峰值：\n');
fprintf('  滤波前 = %.4f\n', peak120_before);
fprintf('  滤波后 = %.4f\n', peak120_after);

fprintf('\n420 Hz 峰值：\n');
fprintf('  滤波前 = %.4f\n', peak420_before);
fprintf('  滤波后 = %.4f\n', peak420_after);

fprintf('\n420 Hz 幅度下降 = %.1f dB\n', ...
    20*log10(peak420_before / peak420_after));

%% 4. 图 1：线性幅度谱对比
figure(1);

plot(f, A_before, 'LineWidth', 1.0);
hold on;
plot(f, A_after, 'LineWidth', 1.4);

xline(120, 'k:');
xline(420, 'k:');

xlabel('频率（Hz）');
ylabel('单边幅度');
legend('滤波前', '滤波后', 'Location', 'best');
title('滤波前后频谱：线性幅度');
xlim([0 700]);
grid on;

%% 5. 图 2：dB 幅度谱对比
figure(2);

plot(f, 20*log10(A_before + eps), 'LineWidth', 1.0);
hold on;
plot(f, 20*log10(A_after  + eps), 'LineWidth', 1.4);

xline(120, 'k:');
xline(420, 'k:');

xlabel('频率（Hz）');
ylabel('幅度（dB）');
legend('滤波前', '滤波后', 'Location', 'best');
title('滤波前后频谱：dB 幅度');
xlim([0 700]);
ylim([-120 5]);
grid on;

%% 6. 计算滤波前 SNR
x_clean_v  = x_clean(:);
x_noisy_v  = x_noisy(:);
noise_before = x_noisy_v - x_clean_v;

%% 跳过滤波器起始过渡，进行公平比较
skip = numel(b);
idx  = (skip+1):numel(x_noisy_v);

PS_before = mean(x_clean_v(idx).^2);
PN_before = mean(noise_before(idx).^2);

SNR_before_dB = 10*log10(PS_before / PN_before);

%% 7. 计算滤波后 SNR
%% 不能直接拿 y 当成"纯信号"
y_signal = filter(b, a, x_clean_v);
y_noise  = filter(b, a, noise_before);

PS_after = mean(y_signal(idx).^2);
PN_after = mean(y_noise(idx).^2);

SNR_after_dB = 10*log10(PS_after / PN_after);
SNR_gain_dB  = SNR_after_dB - SNR_before_dB;

fprintf('\n信号功率（滤波前）= %.6f\n', PS_before);
fprintf('噪声功率（滤波前）= %.6f\n', PN_before);
fprintf('SNR（滤波前）= %.2f dB\n', SNR_before_dB);

fprintf('\n信号功率（滤波后）= %.6f\n', PS_after);
fprintf('噪声功率（滤波后）= %.6f\n', PN_after);
fprintf('SNR（滤波后）= %.2f dB\n', SNR_after_dB);

fprintf('\nSNR 改善 = %.2f dB\n', SNR_gain_dB);

%% 8. 图 3：SNR 柱状对比
figure(3);

bar([SNR_before_dB, SNR_after_dB], 0.55);
set(gca, 'XTickLabel', {'滤波前', '滤波后'});
ylabel('SNR（dB）');
title(sprintf('SNR 改善 = %.2f dB', SNR_gain_dB));
grid on;

%% 9. 基本自检
assert(peak120_after > 0.5*peak120_before, ...
    '120 Hz 有用信号衰减过多，请检查通带设置');

assert(peak420_after < peak420_before, ...
    '420 Hz 干扰没有下降，请检查滤波器');

assert(SNR_after_dB > SNR_before_dB, ...
    '滤波后 SNR 应高于滤波前');

%% 10. 保存结果
save('W8_day3_spectrum_snr.mat', ...
     'f', 'A_before', 'A_after', ...
     'peak120_before', 'peak120_after', ...
     'peak420_before', 'peak420_after', ...
     'SNR_before_dB', 'SNR_after_dB', 'SNR_gain_dB');