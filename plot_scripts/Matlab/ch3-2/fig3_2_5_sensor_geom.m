% FIG3_2_5_SENSOR_GEOM  [ADDED 2026-12-11 user] Hall-sensor placement of thesis Sec. 3.2.4 (d = 3 mm), side view of the
%   y = 0 plane (global axes, origin = workspace centre "+") for the lower pole P1 and the upper pole P2.
%   [MODIFIED 2026-12-11 user] two square figures (P1, P2) only, labelled d and h (no zoom panels).
%   Geometry: FEM_sim Flux/Maxwell function/hexapole/pole_sensor_geometry.m (single source of the sensor geometry; CAD cone,
%             beta 11.49 / 11.01 deg), soff_lower = soff_upper = 3 mm, air = 0.41 mm:
%     d (blue)   = 3 mm, from the pole tip T along the slanted pole surface to the foot F of the sensor (user 2026-12-11)
%     h (orange) = 0.41 mm, from F along the outward surface normal n_k to the sensor base
%     sensor (green) = cylinder, diameter 0.30 mm, thickness 0.10 mm along n_k (section drawn to scale)
%   Style : FEM_sim .claude/rules/figure-style.md (FS 60, LWBOX 5, square 14.5 in, three equally spaced ticks,
%           x ends labelled by text, y ends unlabelled, axis titles in latex, other text tex bold).
%   Output: thesis/figures/ch3/ch3-2/fig3-2-5_sensor_{p1,p2}.png

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
CAL    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell';
addpath(fullfile(CAL, 'function', 'hexapole'), fullfile(CAL, 'common_path'));
c = model_config('long2016_hexapole_halfcut', 'tip40um');
D = 3;  H = 0.41;  SR = 0.15;  ST = 0.10;                    % d, h, sensor radius, thickness [mm]
[pos, nh, geo] = pole_sensor_geometry(c, struct('soff_lower', D*1e-3, 'soff_upper', D*1e-3, 'air', H*1e-3));
xz = @(p) [p(1); p(3)];

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  W = 14.5;  AXPOS = [0.215 0.175 0.700 0.725];
CPOLE = [0.83 0.84 0.88];  CB = [0.05 0.10 0.95];  CO = [0.90 0.45 0.05];  CS = [0.10 0.65 0.25];
LWE = 3;  LWD = 7;

% pole, x ticks, z ticks, label offsets (along the surface normal e3, in mm) for d / h
PAN = {1, [0.6 1.8 3.0],    [-2.4 -1.2 0],  'p1';      % [2026-12-11] step 1.2 mm so that the centre "+" lies inside the frame
       2, [-3.0 -1.8 -0.6], [0 1.2 2.4],    'p2'};

for q = 1:size(PAN, 1)
    k = PAN{q, 1};  xt = PAN{q, 2};  zt = PAN{q, 3};
    s = xt(2) - xt(1);  xl = [xt(1) - s, xt(end) + s];  zl = [zt(1) - s, zt(end) + s];
    T  = xz(geo.tip(:, k)) * 1e3;  e2 = xz(geo.axis(:, k));  r0 = xz(geo.rad0(:, k));
    b  = geo.beta(k);  ev = geo.apex_off(k) * 1e3;  sx = geo.s_ax(k) * 1e3;
    e3 = cos(b) * r0 - sin(b) * e2;                                   % outward normal of the sensor-side surface
    F  = T + sx * e2 + (ev + sx) * tan(b) * r0;                       % foot
    n  = xz(nh(:, k));  n = n / norm(n);  tg = [-n(2); n(1)];
    S0 = xz(pos(:, k)) * 1e3;                                         % sensor base centre
    % [MODIFIED 2026-12-12 user] tip drawn with its R40 um fillet: sphere centre Cf = T + r_f*e2, tangent to the cone at
    %   Pt = Cf + r_f*e3 (axial r_f(1 - sin b) = t_tan); outline = fillet arc T -> Pt, then the cone generator.
    rf = geo.r_tip(k) * 1e3;  Cf = T + rf * e2;  st = rf * (1 - sin(b));
    ph = linspace(0, pi/2 - b, 60);
    arc  = Cf + rf * (-e2 * cos(ph) + r0 * sin(ph));                 % sensor side, T -> Pt
    ss = linspace(st, 8, 400);
    gen = T + e2 .* ss + r0 .* ((ev + ss) * tan(b));
    edg = [arc, gen];
    if c.pole_is_lower(k), oth = T + e2 .* linspace(0, 8, 400);      % half-cut flat face through the axis
    else, oth = [Cf + rf * (-e2 * cos(ph) - r0 * sin(ph)), T + e2 .* ss - r0 .* ((ev + ss) * tan(b))]; end
    body = [edg, fliplr(oth)];
    Pt = arc(:, end);

    fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
    ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
    hold(ax, 'on');
    fill(ax, body(1, :), body(2, :), CPOLE, 'EdgeColor', 'none');
    plot(ax, edg(1, :), edg(2, :), 'k-', 'LineWidth', LWE);
    plot(ax, oth(1, :), oth(2, :), 'k-', 'LineWidth', LWE);
    plot(ax, [arc(1, :) F(1)], [arc(2, :) F(2)], '-', 'Color', CB, 'LineWidth', LWD); % d: along the real surface (fillet + cone) to F [MODIFIED 2026-12-12 user]
    plot(ax, [F(1) S0(1)], [F(2) S0(2)], '-', 'Color', CO, 'LineWidth', LWD);        % h
    R = S0 + [tg * SR, tg * SR + n * ST, -tg * SR + n * ST, -tg * SR, tg * SR];
    fill(ax, R(1, :), R(2, :), CS, 'EdgeColor', 'k', 'LineWidth', 2.5);             % sensor
    plot(ax, 0, 0, 'k+', 'MarkerSize', 45, 'LineWidth', 5);                          % workspace centre
    % labels d (beside the middle of the blue line, air side) and h (beside the orange line)
    % [MODIFIED 2026-12-12 user] d and h written parallel to their segments (as in the reference paper)
    upr = @(v) mod(atan2d(v(2), v(1)) + 90, 180) - 90;                % text angle kept upright, in [-90, 90)
    text(ax, (Pt(1) + F(1)) / 2 + 0.32 * e3(1), (Pt(2) + F(2)) / 2 + 0.32 * e3(2), '{\itd}', ...
         'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Color', CB, 'Rotation', upr(F - Pt));
    % [MODIFIED 2026-12-12 user] h placed on the side its letter top points to (top faces away from the orange line)
    ah = upr(S0 - F);
    % [MODIFIED 2026-12-12 user] h beside the orange line (stem parallel to it), on the tip side, raised along n so that it
    %   clears the pole surface
    sd = tg;  if dot(sd, -e2) < 0, sd = -sd; end
    hl = F + 0.30 * n + 0.26 * sd;
    % [ADDED 2026-12-12 user] vertical nudge: P1 h up, P2 h down
    if c.pole_is_lower(k), hl(2) = hl(2) + 0.07; else, hl(2) = hl(2) - 0.12; end
    text(ax, hl(1), hl(2), '{\ith}', 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', ...
         'Color', CO, 'Rotation', ah - 90);                                  % [MODIFIED 2026-12-12 user] h turned 90 deg clockwise
    % [ADDED 2026-12-12 user] red arrow on the sensor: sensing direction n_k (outward normal), from the sensor centre
    CR = [0.85 0.10 0.10];  LA = 0.55;  HL = 0.16;  HW = 0.10;
    A0 = S0 + n * ST / 2;  A1 = A0 + n * LA;
    plot(ax, [A0(1) A1(1) - n(1) * HL], [A0(2) A1(2) - n(2) * HL], '-', 'Color', CR, 'LineWidth', 6);
    hd = [A1, A1 - n * HL + tg * HW, A1 - n * HL - tg * HW];
    fill(ax, hd(1, :), hd(2, :), CR, 'EdgeColor', 'none');

    axis(ax, 'equal');  xlim(ax, xl);  ylim(ax, zl);
    set(ax, 'XTick', xt, 'YTick', zt, 'XTickLabel', compose('%g', xt), 'YTickLabel', compose('%g', zt), ...
        'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', ...
        'TickDir', 'in', 'TickLength', [0.02 0.02]);
    ytx = zl(1) - 0.064 * diff(zl);
    for xv = xl
        text(ax, xv, ytx, sprintf('%g', xv), 'HorizontalAlignment', 'center', 'FontSize', FS, ...
             'FontWeight', 'bold', 'Clipping', 'off');
    end
    xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, '$z$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
    out = fullfile(OUTDIR, sprintf('fig3-2-5_sensor_%s.png', PAN{q, 4}));
    print(fig, out, '-dpng', '-r150');  close(fig);
    fprintf('wrote %s | T (%.3f, %.3f) F (%.3f, %.3f) base (%.3f, %.3f)\n', out, T, F, S0);
end
