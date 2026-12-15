% FIG3_2_7_SENSING_GRID  [ADDED 2026-12-12 user] sampling grid on the sensing plane of one Hall sensor (thesis Sec. 3.2.4).
%   Same construction as FEM_sim Flux/Maxwell function/hexapole/conv_design_sensor.m (centre-plane Cartesian grid):
%     x_i = -R + 2R i / N_x (i = 0..N_x),  y_j = -R + 2R j / N_y (j = 0..N_y),  keep x^2 + y^2 <= R^2,  R = 0.15 mm.
%   Thesis data use N_x = N_y = 200 (31730 points); drawn here with N_x = N_y = 10 (81 points) so the nodes are visible.
%   Style: FEM_sim .claude/rules/figure-style.md (FS 60, LWBOX 5, square 14.5 in).
%   Output: thesis/figures/ch3/ch3-2/fig3-2-7_sensing_grid.png
clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
R = 0.15;  NX = 10;  NY = 10;
xi = linspace(-R, R, NX + 1);  yj = linspace(-R, R, NY + 1);
[X, Y] = ndgrid(xi, yj);  keep = hypot(X, Y) <= R * (1 + 1e-12);
fprintf('N_x = %d, N_y = %d -> %d points inside the circle\n', NX, NY, nnz(keep));

FS = 60;  LWBOX = 5.0;  W = 14.5;  CK = [0.85 0.10 0.10];  CG = [0.70 0.70 0.70];  CS = [0.10 0.65 0.25];
fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
ax = axes(fig, 'Units', 'normalized', 'Position', [0.215 0.175 0.700 0.725]);
ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
th = linspace(0, 2*pi, 400);
fill(ax, R*cos(th), R*sin(th), CS, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
for x = xi, plot(ax, [x x], [-R R], '-', 'Color', CG, 'LineWidth', 1.5); end
for y = yj, plot(ax, [-R R], [y y], '-', 'Color', CG, 'LineWidth', 1.5); end
plot(ax, R*cos(th), R*sin(th), 'k-', 'LineWidth', 3);
plot(ax, X(~keep), Y(~keep), 'o', 'Color', CG, 'MarkerSize', 12, 'LineWidth', 2);
plot(ax, X(keep), Y(keep), '.', 'Color', CK, 'MarkerSize', 45);
% N_x / N_y annotations (number of equal divisions of the diameter)
text(ax, 0, R + 0.025, sprintf('{\\itN_x} = %d', NX), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold');
text(ax, R + 0.025, 0, sprintf('{\\itN_y} = %d', NY), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Rotation', 90);
axis(ax, 'equal');  xlim(ax, [-0.2 0.2]);  ylim(ax, [-0.2 0.2]);
set(ax, 'XTick', [-0.1 0 0.1], 'YTick', [-0.1 0 0.1], 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, ...
    'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FS);
ylabel(ax, '$y$ (mm)', 'Interpreter', 'latex', 'FontSize', FS);
fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
out = fullfile(OUTDIR, 'fig3-2-7_sensing_grid.png');
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('wrote %s\n', out);
