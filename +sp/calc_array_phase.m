%--------------------------------------------------------------------------
%   steering_vector = calc_array_phase(azDeg, elDeg, elePos, fc)
%--------------------------------------------------------------------------
%   功能：
%   计算阵列接收信号的相位（复数形式）
%--------------------------------------------------------------------------
%   输入:
%           azDeg               方位角（度）
%           elDeg               俯仰角（度）
%           elePos              N×3矩阵，每行 [x y z]（单位：米）
%           fc                  载频（Hz）
%   输出:
%           steering_vector     N×1 复数列向量
%--------------------------------------------------------------------------
%   例子：
%   sv = calc_array_phase(azDeg, elDeg, elePos, fc)     % 输出复数导向矢量
%   calc_array_phase(azDeg, elDeg, elePos, fc)          % 无输出：绘图 + 打印相位（±180°）
%--------------------------------------------------------------------------
function steering_vector = calc_array_phase(azDeg, elDeg, elePos, fc)
% ---------- 输入检查 ----------
if nargin ~= 4
    error('需要四个输入参数：azDeg, elDeg, elePos, fc');
end
if ~isscalar(azDeg) || ~isscalar(elDeg)
    error('azDeg 和 elDeg 必须是标量');
end
if ~isnumeric(elePos) || size(elePos, 2) ~= 3
    error('elePos 必须是 N×3 的数值矩阵，每行为 [x y z]');
end
if ~isscalar(fc) || fc <= 0
    error('fc 必须是正实数标量（载频，单位 Hz）');
end

N = size(elePos, 1);
% ---------- 来波方向矢量（DOA） ----------
u = [cosd(elDeg) * cosd(azDeg); ...
     cosd(elDeg) * sind(azDeg); ...
     sind(elDeg)];
u = u / norm(u);  % 单位化

% ---------- 计算复数导向矢量 ----------
c = 299792458;                     % 光速 (m/s)
lambda = c / fc;
k = 2 * pi / lambda;
proj = elePos * u;           % 波程差（米）
steering_vector = exp(-1j * k * proj);  % 复数导向矢量
steering_vector = steering_vector(:);   % 确保列向量

% ---------- 无输出时：绘图 + 打印相位 ----------
if nargout == 0
    figure('Name', 'Array Geometry and Signal Direction', ...
           'NumberTitle', 'off', 'Color', 'w');
    plot3(elePos(:,1), elePos(:,2), elePos(:,3), 'ro', ...
          'MarkerSize', 8, 'MarkerFaceColor', 'r');
    hold on;

    % 标注阵元编号
    for i = 1:N
        text(elePos(i,1), elePos(i,2), elePos(i,3), ...
             sprintf(' %d', i), 'FontSize', 9, ...
             'VerticalAlignment', 'bottom', ...
             'HorizontalAlignment', 'left');
    end

    % 绘制来波方向（从信号源指向原点）
    scale = max(vecnorm(elePos, 2, 2));
    if scale == 0, scale = 1; end
    L = scale * 1.2;
    quiver3(u(1)*L, u(2)*L, u(3)*L, ...
            -u(1)*L, -u(2)*L, -u(3)*L, ...
            'b', 'LineWidth', 2, 'MaxHeadSize', 0.5);

    text(u(1)*L*1.05, u(2)*L*1.05, u(3)*L*1.05, ...
         sprintf('AOA: az=%.1f°, el=%.1f°', azDeg, elDeg), ...
         'FontSize', 10, 'Color', 'b', 'FontWeight', 'bold');

    xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
    title('Array Geometry with Signal Direction of Arrival (DOA)');
    grid on; axis equal; view(3); hold off;

    % ---------- 打印相位（±180°） ----------
    phase_rad = angle(steering_vector);      % 返回 [-π, π]
    phase_deg = rad2deg(phase_rad);          % 自动在 [-180, 180]

    fprintf('各阵元相位（相对于原点，范围 ±180°）:\n');
    T = table((1:N)', phase_deg, ...
        'VariableNames', {'Element', 'Phase_deg'});
    disp(T);
end
end