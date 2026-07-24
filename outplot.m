clc
close all

fig_width_single = 8.5;
fig_height_single = 6.5;
fig_height_sub = 10.0;

fontSize_main = 10.5;
fontName_en = 'Times New Roman';
fontName_cn = 'SimSun';

lineWidth_main = 1.5;
lineWidth_light = 1.2;
lineWidth_box = 0.8;
markerSize_large = 80;
markerSize_medium = 50;

colors = [
    0.000, 0.270, 0.525;
    0.800, 0.290, 0.000;
    0.000, 0.500, 0.300;
    0.500, 0.350, 0.700;
    0.850, 0.550, 0.000;
    0.200, 0.600, 0.800;
    0.600, 0.100, 0.100;
    0.300, 0.300, 0.300;
];

set(groot,'defaultTextInterpreter','tex');
set(groot,'defaultLegendInterpreter','tex');
set(groot,'defaultAxesTickLabelInterpreter','tex');
set(groot,'defaultAxesFontName', fontName_en);
set(groot,'defaultTextFontName', fontName_en);
set(groot,'defaultLegendFontName', fontName_en);

figure(3)
set(gcf, 'Units', 'centimeters', 'Position', [2, 2, fig_width_single, fig_height_single], 'Color', 'w');
h_plot3 = plot(out.tout, out.err, 'LineWidth', lineWidth_main);

for i = 1:8
    set(h_plot3(i), 'Color', colors(i,:));
    if i > 4, set(h_plot3(i), 'LineStyle', '--'); end
end

xlabel('时间(s)', 'FontSize', fontSize_main, 'FontName', fontName_cn);
ylabel('误差(pixels)', 'FontSize', fontSize_main, 'FontName', fontName_cn);

set(gca, 'FontSize', fontSize_main, 'LineWidth', lineWidth_box, 'TickDir', 'in', 'Box', 'on');
hl3 = legend('$u_1$', '$v_1$', '$u_2$', '$v_2$', '$u_3$', '$v_3$', '$u_4$', '$v_4$', ...
    'Interpreter', 'latex', 'FontSize', fontSize_main, 'FontName', fontName_en, 'Box', 'off', 'NumColumns', 2);
grid off;

figure(4)
set(gcf, 'Units', 'centimeters', 'Position', [2+fig_width_single, 2, fig_width_single, fig_height_single], 'Color', 'w');
set(gca, 'YDir','reverse', 'LineWidth', lineWidth_box, 'TickDir', 'in', 'FontSize', fontSize_main, 'Box', 'on');
grid off; hold on;

num_steps = length(out.tout);
pplot = zeros(num_steps, 8);
for i=1:num_steps
    pdout=out.p(:,:,i);
    pplot(i,:)=pdout(:)';
end
x1 = pplot(:, 1); y1 = pplot(:, 2);
x2 = pplot(:, 3); y2 = pplot(:, 4);
x3 = pplot(:, 5); y3 = pplot(:, 6);
x4 = pplot(:, 7); y4 = pplot(:, 8);

plot(x1, y1, '--', 'LineWidth', lineWidth_main, 'Color', colors(1,:), 'DisplayName', 'p1');
plot(x2, y2, '--', 'LineWidth', lineWidth_main, 'Color', colors(2,:), 'DisplayName', 'p2');
plot(x3, y3, '--', 'LineWidth', lineWidth_main, 'Color', colors(3,:), 'DisplayName', 'p3');
plot(x4, y4, '--', 'LineWidth', lineWidth_main, 'Color', colors(4,:), 'DisplayName', 'p4');

scatter(x1(1), y1(1), markerSize_medium, colors(1,:), 'o', 'filled', 'DisplayName', '起点');
scatter(x2(1), y2(1), markerSize_medium, colors(2,:), 'o', 'filled', 'HandleVisibility', 'off');
scatter(x3(1), y3(1), markerSize_medium, colors(3,:), 'o', 'filled', 'HandleVisibility', 'off');
scatter(x4(1), y4(1), markerSize_medium, colors(4,:), 'o', 'filled', 'HandleVisibility', 'off');
scatter(x1(end), y1(end), markerSize_large, colors(1,:), 'x', 'LineWidth', 2.0, 'DisplayName', '终点');
scatter(x2(end), y2(end), markerSize_large, colors(2,:), 'x', 'LineWidth', 2.0, 'HandleVisibility', 'off');
scatter(x3(end), y3(end), markerSize_large, colors(3,:), 'x', 'LineWidth', 2.0, 'HandleVisibility', 'off');
scatter(x4(end), y4(end), markerSize_large, colors(4,:), 'x', 'LineWidth', 2.0, 'HandleVisibility', 'off');

squareStartX = [x1(1), x2(1), x3(1), x4(1), x1(1)];
squareStartY = [y1(1), y2(1), y3(1), y4(1), y1(1)];
fill(squareStartX, squareStartY, [0.8, 0.8, 0.8], 'FaceAlpha', 0.3, 'EdgeColor', [0.5 0.5 0.5], 'LineWidth', 1, 'DisplayName', '起点位姿');

squareEndX = [x1(end), x2(end), x3(end), x4(end), x1(end)];
squareEndY = [y1(end), y2(end), y3(end), y4(end), y1(end)];
fill(squareEndX, squareEndY, [0.7, 0.85, 0.95], 'FaceAlpha', 0.3, 'EdgeColor', [0.4 0.6 0.8], 'LineWidth', 1, 'DisplayName', '终点位姿');
hold off

hl4 = legend('Location', 'northwest', 'FontSize', fontSize_main, 'Box', 'off');
apply_cn_font(hl4, fontName_cn);
xlabel('$u$ (pixels)', 'Interpreter', 'latex', 'FontSize', fontSize_main, 'FontName', fontName_en);
ylabel('$v$ (pixels)', 'Interpreter', 'latex', 'FontSize', fontSize_main, 'FontName', fontName_en);
xlim([0, 1024]); ylim([0, 1024]);

figure(5); clf;
set(gcf, 'Units', 'centimeters', 'Position', [2, 10, 8.5, 6.5], 'Color', 'w');

ax5 = axes('Parent', gcf);
hold(ax5, 'on');
grid(ax5, 'on');
set(ax5, 'LineWidth', 0.8, 'TickDir', 'in', 'Box', 'on', ...
    'FontSize', 10.5, 'FontName', 'Times New Roman', ...
    'GridLineStyle', '--', 'GridAlpha', 0.2);

PP = transl(out.Trobot);

color_path  = [0.000,0.270,0.525];
color_start = [0.000,0.500,0.300];
color_end   = [0.800,0.290,0.000];

plot3(PP(:,1), PP(:,2), PP(:,3), '-', ...
    'LineWidth', 1.5, ...
    'Color', color_path, ...
    'DisplayName', '相机轨迹');

scatter3(PP(1,1), PP(1,2), PP(1,3), 50, ...
    'MarkerFaceColor', color_start, ...
    'MarkerEdgeColor', 'k', ...
    'Marker', 'o', ...
    'LineWidth', 0.6, ...
    'DisplayName', '起点');

scatter3(PP(end,1), PP(end,2), PP(end,3), 60, ...
    'MarkerFaceColor', color_end, ...
    'MarkerEdgeColor', 'k', ...
    'Marker', 's', ...
    'LineWidth', 0.6, ...
    'DisplayName', '终点');

view(ax5, 45, 30);
axis(ax5, 'vis3d');
axis(ax5, 'tight');

x_lims = get(ax5, 'XLim'); y_lims = get(ax5, 'YLim'); z_lims = get(ax5, 'ZLim');
dx = diff(x_lims)*0.1; dy = diff(y_lims)*0.1; dz = diff(z_lims)*0.1;
set(ax5, 'XLim', [x_lims(1)-dx, x_lims(2)+dx], ...
         'YLim', [y_lims(1)-dy, y_lims(2)+dy], ...
         'ZLim', [z_lims(1)-dz, z_lims(2)+dz]);

xlabel('$X$ (m)', 'Interpreter', 'latex', 'FontSize', 10.5, 'FontName', 'Times New Roman');
ylabel('$Y$ (m)', 'Interpreter', 'latex', 'FontSize', 10.5, 'FontName', 'Times New Roman');
zlabel('$Z$ (m)', 'Interpreter', 'latex', 'FontSize', 10.5, 'FontName', 'Times New Roman');

hl5 = legend('Location', 'best', 'FontSize', 10.5, 'Box', 'off');
apply_cn_font(hl5, 'SimSun');

hold(ax5, 'off');

figure(6)
set(gcf, 'Units', 'centimeters', 'Position', [2+fig_width_single, 10, fig_width_single, fig_height_single], 'Color', 'w');

if ndims(out.v) == 3
    qd_data = squeeze(out.v)';
else
    qd_data = out.v;
end

h_plot6 = plot(out.tout, qd_data(:, 1:6), 'LineWidth', lineWidth_main);

for i = 1:6
    set(h_plot6(i), 'Color', colors(i,:));
    if i > 3
        set(h_plot6(i), 'LineStyle', '--');
    end
end

xlabel('时间 (s)', 'FontSize', fontSize_main, 'FontName', fontName_cn);
ylabel('关节角速度 (rad/s)', 'FontSize', fontSize_main, 'FontName', fontName_cn);

hl6 = legend('$\dot{q}_1$', '$\dot{q}_2$', '$\dot{q}_3$', '$\dot{q}_4$', '$\dot{q}_5$', '$\dot{q}_6$', ...
    'Location', 'best', 'Interpreter', 'latex', 'FontSize', fontSize_main, 'Box', 'off', 'NumColumns', 2);

set(gca, 'FontSize', fontSize_main, 'LineWidth', lineWidth_box, 'TickDir', 'in', 'Box', 'on');
grid off;

figure(7)
set(gcf, 'Units', 'centimeters', 'Position', [2, 16.5, fig_width_single, fig_height_single], 'Color', 'w');

M_data = out.M(:);

plot(out.tout, M_data, 'LineWidth', lineWidth_main, 'Color', colors(5,:));

xlabel('时间 (s)', 'FontSize', fontSize_main, 'FontName', fontName_cn);
ylabel('可操作度 $M$', 'Interpreter', 'latex', 'FontSize', fontSize_main, 'FontName', fontName_en);

set(gca, 'FontSize', fontSize_main, 'LineWidth', lineWidth_box, 'TickDir', 'in', 'Box', 'on');
grid off;

function apply_cn_font(h, fontName_cn)
    if nargin < 2 || isempty(fontName_cn) || ~ishandle(h), return; end
    try set(h, 'FontName', fontName_cn); catch
        if iscell(h), for i = 1:numel(h), if isgraphics(h{i}), set(h{i}, 'FontName', fontName_cn); end, end, end
    end
end