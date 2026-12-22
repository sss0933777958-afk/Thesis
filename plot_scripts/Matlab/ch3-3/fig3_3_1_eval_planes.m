% FIG3_3_1_EVAL_PLANES  [ADDED 2026-12-14 thesis user] Sec. 3.3 evaluation region (geometry only, no data):
%   sphere shell of radius r_w = 150 um centred at the workspace centre, and the three orthogonal planes of the
%   ACTUATOR frame (x_a y_a, y_a z_a, x_a z_a; user 2026-12-14) through the centre, drawn as disks of radius r_w,
%   with a legend naming the planes (user 2026-12-14; actuator-frame arrows not drawn).
%   Frame : global x, y, z (origin = workspace centre, z vertical, x toward P1), mm (as Fig. 3.11).
%   Style : FEM_sim figure-style.md (FS 60, LWBOX 5, square 14.5 in, 3-D box with 9 edges (rule 16), equal axes);
%           sphere and camera as plot_scripts/Matlab/ch2-2/fig2_2_5_calib_points.m.
%   Output: thesis/figures/ch3/ch3-2/fig3-3-1_eval_planes.png (folder chosen by the user)

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');

RW = 0.15;                                           % [2026-12-22 user] evaluation radius = workspace 150 um [mm] (2026-12-14 was 0.5)
% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  W = 14.5;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];  CG = [0.05 0.55 0.20];
FA = 0.35;  LWP = 3.0;                               % plane face alpha, plane outline width
LIM = 0.2;  TK = [-0.15 0 0.15];                     % [2026-12-22] scaled with RW (was LIM 0.6, TK +-0.5)
XLP = [0.04 -0.29 -0.27];  YLP = [0.25 -0.02 -0.27];   % [2026-12-22] scaled with LIM 0.2 (was x3 for LIM 0.6)
VIEW = [64 25];
FSLEG = 45;
s23 = sqrt(2/3);  r3 = 1/sqrt(3);
RACT = [ s23,        0,          -r3;               % rows: x_a, y_a, z_a in global axes (as fig2_2_5_calib_points.m)
        -s23/2,      sqrt(2)/2,  -r3;
         s23/2,      sqrt(2)/2,   r3];

fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
AXPOS = [0.25 0.14 0.66 0.66];   % as Fig. 3.11, 0.03 lower (legend top right)
ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
hold(ax, 'on');

% sphere shell (radius r_w)
[sx, sy, sz] = sphere(48);
surf(ax, RW*sx, RW*sy, RW*sz, 'FaceColor', [0.85 0.88 0.95], 'FaceAlpha', 0.18, ...
     'EdgeColor', [0.55 0.65 0.85], 'EdgeAlpha', 0.25, 'LineWidth', 0.5);

% three orthogonal planes of the actuator frame through the centre, as disks of radius r_w
t = linspace(0, 2*pi, 181).';
PL = {1, 2, CB, '{\itx}_{\ita}{\ity}_{\ita} plane';
      2, 3, CR, '{\ity}_{\ita}{\itz}_{\ita} plane';
      1, 3, CG, '{\itx}_{\ita}{\itz}_{\ita} plane'};
hP = gobjects(3, 1);
for k = 1:3
    Q = RW * (cos(t) * RACT(PL{k,1}, :) + sin(t) * RACT(PL{k,2}, :));
    hP(k) = fill3(ax, Q(:,1), Q(:,2), Q(:,3), PL{k,3}, 'FaceAlpha', FA, 'EdgeColor', PL{k,3}, 'LineWidth', LWP);
end
% [2026-12-14 user] actuator-frame arrows removed; the legend names the planes
plot3(ax, 0, 0, 0, '+', 'MarkerSize', 30, 'Color', 'k', 'LineWidth', 4);

axis(ax, 'equal');  xlim(ax, [-LIM LIM]);  ylim(ax, [-LIM LIM]);  zlim(ax, [-LIM LIM]);
view(ax, VIEW);  box(ax, 'off');  grid(ax, 'off');
set(ax, 'XTick', TK, 'YTick', TK, 'ZTick', TK, 'FontSize', FS, 'FontWeight', 'bold', ...
    'LineWidth', LWBOX, 'TickLength', [0.025 0.025], 'Clipping', 'off', ...
    'XTickLabelRotation', 0, 'YTickLabelRotation', 0, 'ZTickLabelRotation', 0);
xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB, 'Rotation', -42);
ylabel(ax, '$y$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB, 'Rotation', 12);
ax.XLabel.Position = XLP;  ax.YLabel.Position = YLP;
zlabel(ax, '$z$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
draw_box_(ax, [-LIM LIM], LWBOX);
lg = legend(ax, hP, PL(:,4), 'Location', 'northeast', 'FontSize', FSLEG, 'FontWeight', 'bold');   % rule 15: inside, top right
lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
ax.Position = AXPOS;
% [2026-12-14 user] legend in the top-right corner of the canvas; axes moved down 0.03 so the box corner clears it
lg.Units = 'normalized';  lg.Position(1:2) = [0.985 - lg.Position(3), 0.985 - lg.Position(4)];

fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
out = fullfile(OUTDIR, 'fig3-3-1_eval_planes.png');
print(fig, out, '-dpng', '-r150');
close(fig);
fprintf('wrote %s\n', out);

% =====================================================================================
function draw_box_(ax, L, lw)
% 3-D frame: of the cube's 12 edges draw the 9 that do not meet at the corner nearest the camera (rule 16).
    v = [L(1) L(1) L(1); L(2) L(1) L(1); L(1) L(2) L(1); L(2) L(2) L(1);
         L(1) L(1) L(2); L(2) L(1) L(2); L(1) L(2) L(2); L(2) L(2) L(2)];
    E = [1 2; 1 3; 2 4; 3 4; 5 6; 5 7; 6 8; 7 8; 1 5; 2 6; 3 7; 4 8];
    cp = campos(ax);  [~, ic] = min(vecnorm(v - cp, 2, 2));
    for k = 1:size(E, 1)
        if any(E(k, :) == ic), continue; end
        plot3(ax, v(E(k,:), 1), v(E(k,:), 2), v(E(k,:), 3), 'k-', 'LineWidth', lw);
    end
end
