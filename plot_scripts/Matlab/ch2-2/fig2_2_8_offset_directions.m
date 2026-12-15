% FIG2_2_8_OFFSET_DIRECTIONS  Schematic of the radial / tangential / vertical directions of a charge offset,
%   illustrated with the lower pole P3 (Sec. 2.3.5, Table 2.3).
%   (a) top view (x-y): P3 outline, P3 azimuth line (120 deg), charge (horizontal position), radial + tangential
%   (b) vertical section along the P3 azimuth (radial distance - z): half-cylinder cone outline (flat top through
%       its axis), y_a axis (35.26 deg below horizontal), charge on y_a, radial + vertical
%       (tangential = radial rotated +90 deg in the horizontal plane -> into the page in (b); not drawn, user 2026-12-09)
%   Geometry: FEM_sim Flux/Maxwell config/long2016_hexapole_halfcut/tip40um/mt_constants.m
%     tips on the 0.5 mm sphere (horizontal 0.5*sqrt(2/3), z = -0.5/sqrt(3) mm), P3 azimuth 120 deg,
%     POLE_TIP_R = 40 um, cone half-angle beta = atan(POLE_R / POLE_CONE_LEN) = atan(3/15);
%     tip arc joins the cone tangentially at psi = pi/2 - beta.
%     Charge: single-parameter l_hat = 897.22 um along y_a (calib_current_maxwell_sph06_0p01_fcons_axshN79_R150_single.mat; 2026-12-11).
%   Output: thesis/figures/ch2/ch2-2/fig2-2-8_offset_dir_top.png, fig2-2-8_offset_dir_side.png
%   Style : FEM_sim .claude/rules/figure-style.md, same conventions as fig2_2_4_rms_ladder.m
%           (FS 60, LWBOX 5, square 14.5 in, ticks bold default font / axis titles latex, box with ticks on all
%            sides, x ends labelled by text, y ends unlabelled, three interior ticks); text in English (user).
%   [ADDED 2026-12-09 user] replaces the matplotlib draft (fig2_2_8_offset_directions.py, removed).

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');   % [2026-12-11] figures reorganised

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  FSTXT = 52;  LWBOX = 5.0;  LWPOLE = 4.0;  LWAX = 3.5;  LWARR = 7.0;  MS = 30;
W = 14.5;  AXPOS = [0.235 0.170 0.690 0.700];
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];  CT = [0.05 0.55 0.20];  CV = [0.50 0.15 0.65];
CPOLE = [0.91 0.92 0.94];  CEDGE = [0.30 0.32 0.38];

% ---- geometry [mm] ----
R0 = 0.5;  ELL = 0.86087;   % [2026-12-13 user] thesis data = 0.05 mm (long_fei_sphere1mm_0p05.aedt, variant maxwell_sph1mm_0p05), single N_c = 43 (was 0.87072)
%   % [2026-12-12] single-parameter l_hat, b_0.02 + flux conservation, N_c = 43
AZ = 120 * pi/180;            % [2026-12-11] restored: had been swallowed by the comment above
r_tip = R0 * sqrt(2/3);  z_tip = -R0 / sqrt(3);
r_q = ELL * sqrt(2/3);   z_q = -ELL / sqrt(3);
RF = 0.040;  BETA = atan2(3, 15);  L = 3.0;  AL = 0.25;
psi = linspace(0, pi/2 - BETA, 40);
ts = RF * (1 - sin(BETA));  rt = RF * cos(BETA);  t = linspace(ts, L, 40);
s_prof   = [RF * (1 - cos(psi)), t(2:end)];
rho_prof = [RF * sin(psi), rt + (t(2:end) - ts) * tan(BETA)];

% ================= (a) top view =================
[fig, ax] = new_ax_(W, AXPOS);
er = [cos(AZ); sin(AZ)];  et = [-sin(AZ); cos(AZ)];
tip = r_tip * er;
up = tip + er .* s_prof + et .* rho_prof;   lo = tip + er .* s_prof - et .* rho_prof;
P = [fliplr(lo), up];
patch(ax, P(1,:), P(2,:), CPOLE, 'EdgeColor', 'none');
plot(ax, P(1,:), P(2,:), '-', 'Color', CEDGE, 'LineWidth', LWPOLE);
plot(ax, [0 2*er(1)], [0 2*er(2)], 'k--', 'LineWidth', LWAX);
plot(ax, [0 0.15], [0 0], 'k-', 'LineWidth', LWAX);
th = linspace(0, AZ, 60);  plot(ax, 0.12*cos(th), 0.12*sin(th), 'k-', 'LineWidth', LWAX);
text(ax, 0.07, 0.14, '120\circ', 'FontSize', FSTXT, 'FontWeight', 'bold', 'VerticalAlignment', 'bottom', ...
     'HorizontalAlignment', 'center');   % [2026-12-09 user] keep clear of the right frame
plot(ax, 0, 0, 'k+', 'MarkerSize', 40, 'LineWidth', LWAX + 1);
q = r_q * er;
arrow_(ax, q, q + AL*er, CR, LWARR);
arrow_(ax, q, q + AL*et, CT, LWARR);
plot(ax, q(1), q(2), 'o', 'MarkerSize', MS, 'MarkerFaceColor', CB, 'MarkerEdgeColor', CB);
text(ax, q(1) + AL*er(1) + 0.04, q(2) + AL*er(2), 'Radial', 'Color', CR, 'FontSize', FSTXT, 'FontWeight', 'bold');
text(ax, q(1) + AL*et(1), q(2) + AL*et(2) - 0.07, 'Tangential', 'Color', CT, 'FontSize', FSTXT, ...
     'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
text(ax, -0.95, 0.90, 'P3', 'FontSize', FSTXT, 'FontWeight', 'bold');
finish_(ax, [-1.0 0.2], [-0.7 -0.4 -0.1], [-0.2 1.0], [0.1 0.4 0.7], '%.1f', FS, LWBOX);
xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
ylabel(ax, '$y$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
save_(fig, W, fullfile(OUTDIR, 'fig2-2-8_offset_dir_top.png'));

% ================= (b) vertical section along the P3 azimuth =================
[fig, ax] = new_ax_(W, AXPOS);
X = [r_tip + s_prof, fliplr(r_tip + s_prof)];
Z = [z_tip - rho_prof, z_tip * ones(size(s_prof))];
patch(ax, X, Z, CPOLE, 'EdgeColor', 'none');
plot(ax, X, Z, '-', 'Color', CEDGE, 'LineWidth', LWPOLE);
d = [sqrt(2/3); -1/sqrt(3)];
% [2026-12-09 user] y_a: black dashed line as before; ONLY the arrow head follows x_a of fig2_2_6_charge_pos.m
%   (open chevron, 0.08 x-range before the frame); label next to the head: 0.03 mm back along the line, 0.06 mm below
XLb = [0 1.0];  ZLb = [-0.75 0.25];
hd = axis_line_(ax, d, XLb, ZLb, 'k', LWAX);
nn = [-d(2); d(1)];
P = hd - 0.03 * d - 0.06 * nn;   % [2026-12-09 user] closer to the head
text(ax, P(1), P(2), '$y_a$', 'Interpreter', 'latex', 'FontSize', FSTXT, 'HorizontalAlignment', 'center');
plot(ax, [0 1.0], [0 0], '-', 'Color', [0.6 0.6 0.6], 'LineWidth', LWAX * 0.6);
th = linspace(-35.26, 0, 40) * pi/180;  plot(ax, 0.25*cos(th), 0.25*sin(th), 'k-', 'LineWidth', LWAX);
text(ax, 0.27, -0.03, '35.26\circ', 'FontSize', FSTXT, 'FontWeight', 'bold', 'VerticalAlignment', 'top');
% [2026-12-09 user] no '+' at the origin here: it sits on the left frame and distorts the z = 0 tick
arrow_(ax, [r_q; z_q], [r_q + AL; z_q], CR, LWARR);
arrow_(ax, [r_q; z_q], [r_q; z_q + AL], CV, LWARR);
plot(ax, r_q, z_q, 'o', 'MarkerSize', MS, 'MarkerFaceColor', CB, 'MarkerEdgeColor', CB);
text(ax, r_q + AL/2 + 0.02, z_q + 0.055, 'Radial', 'Color', CR, 'FontSize', FSTXT, 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');   % [2026-12-09 user] above the arrow, right of Vertical
text(ax, r_q - 0.03, z_q + AL, 'Vertical', 'Color', CV, 'FontSize', FSTXT, 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'right');
text(ax, 0.80, -0.22, 'P3', 'FontSize', FSTXT, 'FontWeight', 'bold');
finish_(ax, XLb, [0.2 0.5 0.8], ZLb, [-0.5 -0.25 0], '%g', FS, LWBOX);   % [2026-12-09 user] keep the z = 0 tick
xlabel(ax, 'Radial distance (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
ylabel(ax, '$z$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
save_(fig, W, fullfile(OUTDIR, 'fig2-2-8_offset_dir_side.png'));

% =====================================================================================
function p1 = axis_line_(ax, d, XL, ZL, col, LW)
% dashed axis through the origin, clipped to the frame; open chevron head at the + end (head geometry copied from
%   fig2_2_6_charge_pos.m, without its white halo). Returns the head point.
    d = d(:) / norm(d);   ts = [XL / d(1), ZL / d(2)];   tin = [];
    for t = ts
        q = t * d;
        if q(1) >= XL(1) - 1e-9 && q(1) <= XL(2) + 1e-9 && q(2) >= ZL(1) - 1e-9 && q(2) <= ZL(2) + 1e-9
            tin(end + 1) = t; %#ok<AGROW>
        end
    end
    mg = 0.08 * diff(XL);   t0 = min(tin);   t1 = max(tin) - mg / abs(d(1));
    p0 = t0 * d;   p1 = t1 * d;
    hl = 0.05 * diff(XL);   R = @(a) [cos(a) -sin(a); sin(a) cos(a)];   Wg = [R(0.45) * (-d), R(-0.45) * (-d)];
    plot(ax, [p0(1) p1(1)], [p0(2) p1(2)], '--', 'Color', col, 'LineWidth', LW);
    for w = Wg
        plot(ax, [p1(1) p1(1) + w(1) * hl], [p1(2) p1(2) + w(2) * hl], '-', 'Color', col, 'LineWidth', LW);
    end
end

function [fig, ax] = new_ax_(W, AXPOS)
    fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
    ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
    hold(ax, 'on');
end

function finish_(ax, xl, xt, yl, yt, yfmt, FS, LWBOX)
% equal aspect (square frame, equal spans); x ends labelled by text, y ends unlabelled
    xlim(ax, xl);  ylim(ax, yl);  daspect(ax, [1 1 1]);
    set(ax, 'XTick', xt, 'XTickLabel', compose('%.1f', xt), 'YTick', yt, 'YTickLabel', compose(yfmt, yt), ...
        'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', ...
        'TickDir', 'in', 'TickLength', [0.02 0.02]);
    ytx = yl(1) - 0.064 * diff(yl);
    for xv = xl
        text(ax, xv, ytx, sprintf('%.1f', xv), 'HorizontalAlignment', 'center', 'FontSize', FS, ...
             'FontWeight', 'bold', 'Clipping', 'off');
    end
end

function arrow_(ax, p, q, col, lw, ls)
% straight arrow in data units (equal aspect): shaft (line style ls, default solid) + filled triangular head
    if nargin < 6, ls = '-'; end
    p = p(:);  q = q(:);  u = (q - p) / norm(q - p);  n = [-u(2); u(1)];
    hl = 0.07;  hw = 0.030;  b = q - hl * u;
    plot(ax, [p(1) b(1)], [p(2) b(2)], ls, 'Color', col, 'LineWidth', lw);
    patch(ax, [q(1), b(1) + hw*n(1), b(1) - hw*n(1)], [q(2), b(2) + hw*n(2), b(2) - hw*n(2)], col, 'EdgeColor', col);
end

function save_(fig, W, out)
    fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
    print(fig, out, '-dpng', '-r150');
    close(fig);
    fprintf('wrote %s\n', out);
end
