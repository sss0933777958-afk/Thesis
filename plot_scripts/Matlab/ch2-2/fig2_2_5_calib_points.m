% FIG2_2_5_CALIB_POINTS  Selected calibration points of Sec. 2.3.5 in 3-D (thesis Eq. (2.40)):
%   centre + N_r points on each of the six actuator axes (+-x_a, +-y_a, +-z_a), r_k = (k / N_r) r_w, r_w = 150 um.
%     single-parameter model  : N_r = 7 -> N_c = 43  (blue points)   [2026-12-12: b_0.02 + constraint, 10 % rule]
%     eighteen-parameter model: N_r = 9 -> N_c = 55  (red points)
%   [MODIFIED 2026-12-11 user] N_c chosen by the 5 % rule of thesis Eq. (3.25) on FEM_sim rms_ladder_sph06_0p01_fcons.mat
%   (sph_0.6, flux-conservation constraint, plain RMSE); previously 55 / 73 (b_0.02, 10 % rule)
%   Frame : Maxwell global axes shifted so the workspace centre is the origin (x, y, z in mm, plotting only);
%           actuator axes x_a / y_a / z_a = tip directions of P1 / P3 / P5 (FEM_sim mt_constants.m R_act).
%   Style : like Fig. 2.10(a): transparent calibration sphere (radius r_w), dashed actuator-axis lines,
%           blue actuator-frame arrows, black + at the centre; FEM_sim figure-style.md (FS 60, LWBOX 5,
%           square 14.5 in, 3-D box with 9 edges (rule 16), equal axes, blue / red per rule 11).
%   Output: thesis/figures/ch3/ch3-2/fig2-2-5_calib_points_{single,eighteen}.png (folder moved 2026-12-11)

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');   % [2026-12-11] figures reorganised

RW  = 0.15;                                          % r_w [mm]
CAS = {'single', 7, [0.05 0.10 0.95];  'eighteen', 9, [0.85 0.10 0.10]};   % [2026-12-12 user] thesis data = baseline\: N_c = 43 / 55   % [MODIFIED 2026-12-12 user] b_0.02 + flux conservation, 10 % rule: N_c = 43 / 55   % [MODIFIED 2026-12-09] b_0.02 data: N_c = 55 / 73 (was 8 / 6 for sph07)
s23 = sqrt(2/3);  r3 = 1/sqrt(3);
RACT = [ s23,        0,          -r3;               % rows: x_a, y_a, z_a in Maxwell global axes
        -s23/2,      sqrt(2)/2,  -r3;
         s23/2,      sqrt(2)/2,   r3];
U = [RACT(1,:); -RACT(1,:); RACT(2,:); -RACT(2,:); RACT(3,:); -RACT(3,:)];   % +-x_a, +-y_a, +-z_a

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  MS = 15;  W = 14.5;
BLUEAX = [0.16 0.38 0.80];                           % actuator-frame arrows (same blue as Fig. 2.10)
LIM = 0.2;  TK = [-0.15 0 0.15];                   % ticks at +-r_w (0.1 mm steps overlapped on the foreshortened x axis)
XLP = [0.04 -0.29 -0.27];  YLP = [0.25 -0.02 -0.27];   % x / y title positions [mm] (tuned for VIEW)
VIEW = [64 25];                                    % camera like Fig. 2.10(a): x toward lower-left, y toward lower-right
AXN = 'xyz';
LBLP = [0.600 0.366;  0.709 0.469;  0.652 0.609];   % x_a / y_a / z_a label centres [figure-normalized], placed by hand (user 2026-12-09)
LA  = 0.075;                                         % actuator arrow length [mm] (= 0.5 r_w)

for c = 1:size(CAS, 1)
    Nr = CAS{c, 2};  col = CAS{c, 3};
    rk = (1:Nr).' / Nr * RW;
    P = [0 0 0];
    for l = 1:6, P = [P; rk * U(l, :)]; end         %#ok<AGROW>
    assert(size(P, 1) == 6 * Nr + 1);

    fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
    ax = axes(fig, 'Units', 'normalized', 'Position', [0.25 0.17 0.66 0.66]);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
    hold(ax, 'on');
    % transparent calibration sphere (radius r_w)
    [sx, sy, sz] = sphere(48);
    surf(ax, RW*sx, RW*sy, RW*sz, 'FaceColor', [0.85 0.88 0.95], 'FaceAlpha', 0.18, ...
         'EdgeColor', [0.55 0.65 0.85], 'EdgeAlpha', 0.25, 'LineWidth', 0.5);
    % dashed actuator-axis lines through the centre
    for l = 1:2:6
        e = 1.25 * RW * U(l, :);
        plot3(ax, [-e(1) e(1)], [-e(2) e(2)], [-e(3) e(3)], '--', 'Color', [0.35 0.35 0.35], 'LineWidth', 2);
    end
    % calibration points
    plot3(ax, P(:,1), P(:,2), P(:,3), 'o', 'MarkerSize', MS, 'MarkerFaceColor', col, ...
          'MarkerEdgeColor', col, 'LineStyle', 'none');
    % actuator frame arrows + labels
    for a = 1:3
        e = LA * RACT(a, :);
        quiver3(ax, 0, 0, 0, e(1), e(2), e(3), 0, 'Color', BLUEAX, 'LineWidth', 5, 'MaxHeadSize', 0.35);
        % label at a hand-picked figure position, away from the calibration-point lines
        bw = 0.08;  bh = 0.06;
        annotation(fig, 'textbox', [LBLP(a,1)-bw/2 LBLP(a,2)-bh/2 bw bh], 'String', sprintf('$%s_a$', AXN(a)), ...
             'Interpreter', 'latex', 'FontSize', FS, 'Color', BLUEAX, 'EdgeColor', 'none', ...
             'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Margin', 0);
    end
    plot3(ax, 0, 0, 0, '+', 'MarkerSize', 30, 'Color', 'k', 'LineWidth', 4);

    axis(ax, 'equal');  xlim(ax, [-LIM LIM]);  ylim(ax, [-LIM LIM]);  zlim(ax, [-LIM LIM]);
    view(ax, VIEW);  box(ax, 'off');  grid(ax, 'off');
    set(ax, 'XTick', TK, 'YTick', TK, 'ZTick', TK, 'FontSize', FS, 'FontWeight', 'bold', ...
        'LineWidth', LWBOX, 'TickLength', [0.025 0.025], 'Clipping', 'off', ...
        'XTickLabelRotation', 0, 'YTickLabelRotation', 0, 'ZTickLabelRotation', 0);
    % axis titles rotated along their axes, as in Fig. 2.10(a) (measured there: view ~ [64 25])
    xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB, 'Rotation', -42);
    ylabel(ax, '$y$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB, 'Rotation', 12);
    % rotated titles drift away from their axes -> pin them beside the tick labels (data coordinates)
    ax.XLabel.Position = XLP;  ax.YLabel.Position = YLP;
    zlabel(ax, '$z$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    draw_box_(ax, [-LIM LIM], LWBOX);

    fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
    out = fullfile(OUTDIR, sprintf('fig2-2-5_calib_points_%s.png', CAS{c, 1}));
    print(fig, out, '-dpng', '-r150');
    close(fig);
    fprintf('wrote %s | N_r = %d, N_c = %d\n', out, Nr, size(P, 1));
end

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
