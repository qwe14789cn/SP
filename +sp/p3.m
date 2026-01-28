%--------------------------------------------------------------------------
%   p3(signal)
%   p3(signal,fs)
%   p3(signal,[],mark)
%   p3(signal,fs,mark)
%--------------------------------------------------------------------------
%   功能：
%   复信号绘制画图工具，用处较多
%   常见于查看时域复信号，傅里叶变换后信号的幅度和相位信息
%--------------------------------------------------------------------------
%   输入：
%           signal              按照列排列复信号
%           fs                  信号采样率 Hz
%           mark                绘制标记，例如'r--','k-.'
%--------------------------------------------------------------------------
%   例子：
%   暂无
%--------------------------------------------------------------------------
function p3(signal,fs,mark)
if nargin == 1
    plot3(1:size(signal,1),real(signal),imag(signal));
    xlabel('X:点数');ylabel('Y:实部');zlabel('Z:虚部')

elseif nargin == 2
    T = 1/fs;
    plot3((1:size(signal,1)).*T,real(signal),imag(signal));
    xlabel('X:时间');ylabel('Y:实部');zlabel('Z:虚部')
elseif nargin == 3
    if isempty(fs)
        plot3((1:size(signal,1)),real(signal),imag(signal),mark);
        xlabel('X:点数');ylabel('Y:实部');zlabel('Z:虚部')
    else
        T = 1/fs;
        plot3((1:size(signal,1)).*T,real(signal),imag(signal),mark);
        xlabel('X:时间');ylabel('Y:实部');zlabel('Z:虚部')
    end
end
grid on
end