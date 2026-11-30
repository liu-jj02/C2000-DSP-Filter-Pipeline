clear; close all; clc;

%% 1. 基本参数
fs       = 2000;       % 采样率，每秒 2000 个点
T        = 0.5;        % 观察 0.5 秒
f_signal = 120;        % 有用信号频率
f_interf = 420;        % 高频干扰频率
A_signal = 1.0;        % 有用信号幅度
A_interf = 0.7;        % 干扰幅度
A_noise  = 0.2;        % 噪声标准差
seed     = 7;          % 固定随机种子

%% 2. 生成时间轴
N = round(T * fs);     % 总采样点数
t = (0:N-1) / fs;      % 每个采样点对应的时刻

fprintf('采样点数 N = %d\n', N);
fprintf('采样间隔 = %.6f s\n', 1/fs);
fprintf('最后一个时刻 = %.6f s\n', t(end));

%% 3. 固定随机种子
rng(seed);

%% 4. 构造三个组成部分
x_clean  = A_signal * sin(2*pi*f_signal*t);
x_interf = A_interf * sin(2*pi*f_interf*t);
x_noise  = A_noise  * randn(size(t));

%% 5. 合成实际输入
x_noisy = x_clean + x_interf + x_noise;

%% 6. 图 1：有用信号
figure(1);
plot(t, x_clean, 'LineWidth', 1.5);
xlabel('时间（s）');
ylabel('幅值');
title('有用信号：120 Hz 正弦波');
grid on;

%% 7. 图 2：干扰和随机噪声
figure(2);
subplot(2,1,1);
plot(t, x_interf, 'LineWidth', 1.2);
xlabel('时间（s）');
ylabel('幅值');
title('420 Hz 高频干扰');
grid on;

subplot(2,1,2);
plot(t, x_noise, 'LineWidth', 0.8);
xlabel('时间（s）');
ylabel('幅值');
title('随机白噪声');
grid on;

%% 8. 图 3：三部分相加后的实际输入
figure(3);
plot(t, x_noisy, 'LineWidth', 1.0);
xlabel('时间（s）');
ylabel('幅值');
title('滤波前：有用信号 + 高频干扰 + 白噪声');
grid on;

%% 9. 保存本次实验数据
save('W8_day1_signals.mat', ...
     'fs', 'T', 't', ...
     'x_clean', 'x_interf', 'x_noise', 'x_noisy');