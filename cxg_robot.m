function robot = cxg_robot()
%CXG_ROBOT 为长广溪机械臂创建SerialLink模型
%
%   robot = cxg_robot() 返回一个SerialLink对象，该对象代表了
%   基于标准DH参数的六轴长广溪机械臂。
%
%   注意事项:
%   1. 所有参数单位已从图像中的 (mm, deg) 转换为 (m, rad) 
%      以匹配 Robotics Toolbox 的标准。
%   2. 采用的是标准DH (Standard DH) 约定。
%   3. 图像中的 'β' 参数被忽略，因为它不属于运动学模型。

% -----------------------------------------------------------------
% 从图像中提取的DH参数表 (转换为 m 和 rad):
% 关节 |  alpha (rad) |   a (m)  |   d (m)  | theta (rad)
% -----------------------------------------------------------------
%  1   |      0       |   0      |   0.1607 |     0
%  2   |     pi/2     |   0      |   0      |    pi/2
%  3   |      0       |   0.425  |   0      |     0
%  4   |      0       |   0.393  |   0.1133 |    -pi/2
%  5   |    -pi/2     |   0      |   0.099  |     0
%  6   |     pi/2     |   0      |   0.0936 |     0
% -----------------------------------------------------------------

    % 使用 Peter Corke's Robotics Toolbox 的 Link 对象 (标准DH)
    % L = Link('d', d, 'a', a, 'alpha', alpha, 'offset', theta_offset)
    
    L(1) = Link('d', 0.1607, 'a', 0,     'alpha', 0,      'offset', 0);
    L(2) = Link('d', 0,      'a', 0,     'alpha', pi/2,   'offset', pi/2);
    L(3) = Link('d', 0,      'a', 0.425, 'alpha', 0,      'offset', 0);
    L(4) = Link('d', 0.1133, 'a', 0.393, 'alpha', 0,      'offset', -pi/2);
    L(5) = Link('d', 0.099,  'a', 0,     'alpha', -pi/2,  'offset', 0);
   L(6) = Link('d', 0.0936, 'a', 0, 'alpha', 0, 'offset', 0);
    
    % 将连杆组装成 SerialLink 机器人模型
    robot = SerialLink(L, 'name', 'Changguangxi');

end