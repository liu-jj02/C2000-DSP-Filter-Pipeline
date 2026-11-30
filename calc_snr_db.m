function snr_dB = calc_snr_db(signal, noise)

% 输入：
%   signal : 有用信号
%   noise  : 不需要的信号、干扰或噪声
%
% 输出：
%   snr_dB : 信噪比，单位 dB

    signal = signal(:);
    noise  = noise(:);

    ps = mean(signal.^2);
    pn = mean(noise.^2);

    if ps <= 0
        error('信号功率必须大于 0');
    end

    if pn <= 0
        warning('噪声功率为 0，返回 Inf');
        snr_dB = Inf;
        return;
    end

    snr_dB = 10*log10(ps/pn);
end