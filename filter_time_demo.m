clear; close all; clc;

%% 1. 读取 Day 1 保存的数据
load('W8_day1_signals.mat');

fprintf('载入成功：共 %d 个采样点\n', numel(x_noisy));

%% 2. 按指标设计 FIR 低通滤波器
passHz     = 150;      % 通带边缘
stopHz     = 300;      % 阻带边缘
passRipple = 0.5;      % 通带最大变化
stopAtten  = 60;       % 阻带最少衰减

dFir = designfilt('lowpassfir', ...
    'PassbandFrequency', passHz, ...
    'StopbandFrequency', stopHz, ...
    'PassbandRipple', passRipple, ...
    'StopbandAttenuation', stopAtten, ...
    'SampleRate', fs);

%% 3. 取得滤波器系数
b = dFir.Coefficients;
a = 1;                    % FIR 没有输出反馈

order = numel(b) - 1;     % 阶数 = 系数个数 - 1

fprintf('FIR 阶数 = %d\n', order);
fprintf('FIR 抽头数 = %d\n', numel(b));

%% 4. 对含噪信号做滤波
y = filter(b, a, x_noisy);

%% 5. 看滤波器的理论群延迟
gd = grpdelay(b, a, 2048, fs);

fprintf('理论群延迟 = %.2f 个采样点\n', mean(gd));
fprintf('折合时间 = %.2f ms\n', mean(gd)/fs*1000);

%% 6. 图 1：全局时域对比
figure(1);

plot(t, x_noisy, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 0.8);
hold on;

plot(t, y, ...
    'Color', [0 0.35 0.85], ...
    'LineWidth', 1.5);

xlabel('时间（s）');
ylabel('幅值');
legend('滤波前', '滤波后', 'Location', 'best');
title('FIR 低通滤波：全局时域对比');
grid on;

%% 7. 图 2：放大一小段观察
figure(2);

plot(t, x_noisy, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 0.9);
hold on;

plot(t, y, ...
    'Color', [0 0.35 0.85], ...
    'LineWidth', 1.5);

xlim([0.10 0.16]);
xlabel('时间（s）');
ylabel('幅值');
legend('滤波前', '滤波后', 'Location', 'best');
title('稳态区域放大：滤波后应明显更平滑');
grid on;

%% 8. 图 3：观察滤波器启动过程
figure(3);

plot(t, x_noisy, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 0.9);
hold on;

plot(t, y, ...
    'Color', [0 0.35 0.85], ...
    'LineWidth', 1.5);

xlim([0 0.04]);
xlabel('时间（s）');
ylabel('幅值');
legend('滤波前', '滤波后', 'Location', 'best');
title('起始段：滤波器状态从零开始建立');
grid on;

%% 9. 保存 Day 2 结果
save('W8_day2_filtered.mat', ...
     'fs', 't', ...
     'x_clean', 'x_interf', 'x_noise', 'x_noisy', ...
     'b', 'a', 'y');