% SENSOR_GEOM_CHECK  [ADDED 2026-12-11 user] Explanatory figure of the Hall-sensor placement rule, d = 3 mm (not a thesis
%   figure): every segment labelled, one PNG per pole (P1 lower, P2 upper), y = 0 plane, origin = workspace centre.
%   Rule (FEM_sim function/hexapole/pole_sensor_geometry.m):
%     (1) centre -> tip T along the actuator axis: l_o = 0.5 mm
%     (2) tip T -> foot F along the slanted pole surface: d = 3 mm, made of
%           (2a) t_tan  = axial advance of the 40 um tip fillet (P1 0.0328 / P2 0.0311 mm, CAD), counted along the axis
%           (2b) d - t_tan along the cone generatrix, starting at the fillet/cone tangent point
%     (3) foot F -> sensor base along the outward surface normal n_k: h = 0.41 mm
%     (4) sensor: thickness 0.10 mm along n_k, diameter 0.30 mm; sensing (averaging) plane at 0.46 mm from the surface
%   Output: thesis/figures/ch3/ch3-2/sensor_geom_check_p{1,2}.png

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
CAL    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell';
addpath(fullfile(CAL, 'function', 'hexapole'), fullfile(CAL, 'common_path'));
c = model_config('long2016_hexapole_halfcut', 'tip40um');
D = 3;  H = 0.41;  SR = 0.15;  ST = 0.10;
[pos, nh, geo] = pole_sensor_geometry(c, struct('soff_lower', D*1e-3, 'soff_upper', D*1e-3, 'air', H*1e-3));
xz = @(p) [p(1); p(3)];
CP = [0.83 0.84 0.88];  CB = [0.05 0.10 0.95];  CM = [0.85 0.00 0.75];  CO = [0.90 0.45 0.05];
CS = [0.10 0.65 0.25];  CR = [0.85 0.10 0.10];  CG = [0.40 0.40 0.40];  FA = 20;  FT = 24;

for k = [1 2]
    T  = xz(geo.tip(:, k)) * 1e3;  e2 = xz(geo.axis(:, k));  r0 = xz(geo.rad0(:, k));
    b  = geo.beta(k);  rf = geo.r_tip(k) * 1e3;  ev = geo.apex_off(k) * 1e3;  tt = geo.t_tan(k) * 1e3;
    sx = geo.s_ax(k) * 1e3;  e3 = cos(b) * r0 - sin(b) * e2;               % outward cone normal (sensor side)
    C  = T + rf * e2;  Pt = C + rf * e3;                                     % fillet centre / tangent point
    Pa = T + tt * e2;                                                        % axial station t_tan on the axis
    F  = T + sx * e2 + (ev + sx) * tan(b) * r0;                              % foot
    n  = xz(nh(:, k));  n = n / norm(n);  tg = [-n(2); n(1)];
    S0 = xz(pos(:, k)) * 1e3;                                                % sensor base centre
    s  = linspace((Pt - T)' * e2, 5, 400);  edg = T + e2 .* s + r0 .* ((ev + s) * tan(b));
    ps = linspace(0, pi/2 - b, 60);  arc = C + rf * (-e2 .* cos(ps) + r0 .* sin(ps));
    if c.pole_is_lower(k), oth = T + e2 .* linspace(0, 5, 50);              % half-cut flat face through the axis
    else, ss = linspace((Pt - T)' * e2, 5, 400);  oth = T + e2 .* ss - r0 .* ((ev + ss) * tan(b));
          arc2 = C + rf * (-e2 .* cos(ps) - r0 .* sin(ps)); end
    if c.pole_is_lower(k), body = [arc, edg, fliplr(oth)];
    else, body = [fliplr(arc2), arc, edg, fliplr(oth)]; end
    seg2b = (D - tt);                                                        % cone part of d
    fprintf('P%d: t_tan %.4f + cone %.4f = d %.4f mm | s_ax %.4f | |T-F| %.4f | h %.4f | foot (%.3f, %.3f) base (%.3f, %.3f)\n', ...
            k, tt, norm(F - Pt), tt + norm(F - Pt), sx, norm(F - T), abs((S0 - F)' * e3), F, S0);

    fig = figure('Units', 'inches', 'Position', [0.5 0.5 20 11], 'Color', 'w', 'Visible', 'off');
    % ---------------- main view ----------------
    ax = axes(fig, 'Position', [0.04 0.08 0.40 0.86]);  hold(ax, 'on');
    poly_(ax, body, CP);
    plot(ax, [0 T(1)], [0 T(2)], '--', 'Color', CG, 'LineWidth', 2.5);
    plot(ax, 0, 0, 'k+', 'MarkerSize', 22, 'LineWidth', 3);
    plot(ax, [Pt(1) F(1)], [Pt(2) F(2)], '-', 'Color', CB, 'LineWidth', 5);
    plot(ax, [F(1) S0(1)], [F(2) S0(2)], '-', 'Color', CO, 'LineWidth', 4);
    sensor_(ax, S0, n, tg, SR, ST, CS);
    plot(ax, [T(1) F(1)], [T(2) F(2)], 'k.', 'MarkerSize', 22);
    ao = -e3;  if c.pole_is_lower(k), ao = e3; end                          % air side of the drawn surface
    txt_(ax, (T + F) / 2 + 0.22 * e3, '(2)', FA + 4, CB);
    nT = [-T(2); T(1)] / norm(T);  if nT' * e3 < 0, nT = -nT; end
    txt_(ax, T / 2 + 0.15 * nT, '(1)', FA + 4, CG);
    txt_(ax, [0; 0] - 0.18 * nT, 'O', FA, [0 0 0]);
    txt_(ax, T - 0.18 * e2, 'T', FA + 2, [0 0 0]);
    txt_(ax, F + 0.18 * e2 - 0.18 * e3, 'F', FA + 2, [0 0 0]);
    title(ax, sprintf('P%d side view (y = 0)', k), 'FontSize', FT);
    axis(ax, 'equal');  box(ax, 'on');  grid(ax, 'on');  set(ax, 'FontSize', FA - 4);
    xlabel(ax, 'x (mm)');  ylabel(ax, 'z (mm)');
    allp = [0 0; T'; F'; S0' + 0.6 * n'];  pad = 0.5;
    xlim(ax, [min(allp(:, 1)) - pad, max(allp(:, 1)) + pad]);  ylim(ax, [min(allp(:, 2)) - pad, max(allp(:, 2)) + pad]);
    wt = 0.09;  wsz = 0.55;  ct = T + 0.035 * e2;  cs = (F + S0 + n * ST) / 2;
    rectangle(ax, 'Position', [ct' - wt, 2 * wt, 2 * wt], 'EdgeColor', CM, 'LineWidth', 2);
    rectangle(ax, 'Position', [cs' - wsz, 2 * wsz, 2 * wsz], 'EdgeColor', CO, 'LineWidth', 2);
    txt_(ax, ct + 0.25 * nT, 'tip zoom', FA - 6, CM);
    txt_(ax, cs + n * (wsz + 0.12), 'sensor zoom', FA - 6, CO);

    % ---------------- tip zoom ----------------
    a2 = axes(fig, 'Position', [0.47 0.55 0.27 0.39]);  hold(a2, 'on');
    poly_(a2, body, CP);
    plot(a2, arc(1, :), arc(2, :), 'k-', 'LineWidth', 3);
    plot(a2, T(1) + e2(1) * [-0.05 0.3], T(2) + e2(2) * [-0.05 0.3], 'k:', 'LineWidth', 1.5);   % pole axis
    plot(a2, [T(1) Pa(1)], [T(2) Pa(2)], '-', 'Color', CM, 'LineWidth', 6);                  % (2a) t_tan
    plot(a2, [Pa(1) Pt(1)], [Pa(2) Pt(2)], '--', 'Color', CG, 'LineWidth', 1.5);             % station t_tan
    plot(a2, [Pt(1) Pt(1) + 0.2 * (F(1) - Pt(1)) / norm(F - Pt)], ...
             [Pt(2) Pt(2) + 0.2 * (F(2) - Pt(2)) / norm(F - Pt)], '-', 'Color', CB, 'LineWidth', 6);   % (2b) start
    plot(a2, T(1), T(2), 'ko', 'MarkerSize', 12, 'MarkerFaceColor', 'w', 'LineWidth', 2);
    plot(a2, C(1), C(2), 'k.', 'MarkerSize', 18);
    plot(a2, Pt(1), Pt(2), 'ks', 'MarkerSize', 12, 'MarkerFaceColor', CB, 'LineWidth', 1.5);
    txt_(a2, T - 0.020 * e2 - 0.012 * e3, 'T', FA + 2, [0 0 0]);
    txt_(a2, (T + Pa) / 2 - 0.014 * e3, '(2a)', FA + 2, CM);
    txt_(a2, C - 0.014 * e3 + 0.012 * e2, 'C', FA, [0 0 0]);

    txt_(a2, Pt + 0.04 * e2 + 0.016 * e3, '(2b)', FA + 2, CB);
    txt_(a2, Pt + 0.016 * e3 - 0.012 * e2, 'P_t', FA, CB);
    title(a2, 'tip zoom', 'FontSize', FT - 4);
    axis(a2, 'equal');  box(a2, 'on');  grid(a2, 'on');  set(a2, 'FontSize', FA - 6);
    xlim(a2, ct(1) + [-wt wt]);  ylim(a2, ct(2) + [-wt wt]);

    % ---------------- sensor zoom ----------------
    a3 = axes(fig, 'Position', [0.47 0.08 0.27 0.39]);  hold(a3, 'on');
    poly_(a3, body, CP);
    plot(a3, edg(1, :), edg(2, :), 'k-', 'LineWidth', 2);
    plot(a3, [Pt(1) F(1)], [Pt(2) F(2)], '-', 'Color', CB, 'LineWidth', 5);
    plot(a3, [F(1) S0(1)], [F(2) S0(2)], '-', 'Color', CO, 'LineWidth', 5);
    sensor_(a3, S0, n, tg, SR, ST, CS);
    mp = S0 + n * ST / 2;  plot(a3, mp(1) + tg(1) * SR * [-1 1], mp(2) + tg(2) * SR * [-1 1], 'k--', 'LineWidth', 1.5);
    arrow_(a3, S0 + n * ST, S0 + n * (ST + 0.25), CR);
    plot(a3, F(1), F(2), 'k.', 'MarkerSize', 22);
    txt_(a3, F - 0.07 * tg - 0.06 * n, 'F', FA + 2, [0 0 0]);
    txt_(a3, (F + S0) / 2 + 0.07 * tg, '(3)', FA + 2, CO);
    txt_(a3, S0 + n * (ST + 0.12) - tg * 0.20, '(4)', FA + 2, CS * 0.7);

    txt_(a3, mp + tg * (SR + 0.09), 'm', FA, [0 0 0]);
    txt_(a3, S0 + n * (ST + 0.30), 'n_k', FA, CR);
    title(a3, 'sensor zoom', 'FontSize', FT - 4);
    axis(a3, 'equal');  box(a3, 'on');  grid(a3, 'on');  set(a3, 'FontSize', FA - 6);
    xlim(a3, cs(1) + [-wsz wsz]);  ylim(a3, cs(2) + [-wsz wsz]);

    % ---------------- description ----------------
    lines = { sprintf('\\bfP%d (%s pole), d = %g mm', k, ternary_(c.pole_is_lower(k), 'lower', 'upper'), D), '', ...
      '\bfO\rm  workspace centre', '\bfT\rm  pole tip', '\bfF\rm  foot of the sensor on the slanted surface', '', ...
      sprintf('\\color[rgb]{0.4 0.4 0.4}\\bf(1)\\rm\\color{black}  O \\rightarrow T along the actuator axis: \\bfl_o = %.1f mm', norm(T)), '', ...
      sprintf('\\color[rgb]{0.05 0.1 0.95}\\bf(2)\\rm\\color{black}  T \\rightarrow F along the slanted surface: \\bfd = %g mm', D), ...
      sprintf('   \\color[rgb]{0.85 0 0.75}\\bf(2a)\\rm\\color{black} tip fillet, counted as its axial'), ...
      sprintf('         advance \\bft_{tan} = %.4f mm', tt), ...
      sprintf('         (fillet radius %.0f \\mum, centre C)', rf * 1e3), ...
      sprintf('   \\color[rgb]{0.05 0.1 0.95}\\bf(2b)\\rm\\color{black} along the cone from the tangent'), ...
      sprintf('         point P_t to F: \\bfd - t_{tan} = %.4f mm', D - tt), ...
      sprintf('   axial station of F: s_{ax} = %.4f mm', sx), ...
      sprintf('   half cone angle \\beta = %.2f\\circ', b * 180 / pi), '', ...
      sprintf('\\color[rgb]{0.9 0.45 0.05}\\bf(3)\\rm\\color{black}  F \\rightarrow sensor base along the'), ...
      sprintf('      surface normal n_k: \\bfh = %.2f mm', H), '', ...
      sprintf('\\color[rgb]{0.07 0.45 0.17}\\bf(4)\\rm\\color{black}  sensor: diameter \\bf%.2f mm\\rm,', 2 * SR), ...
      sprintf('      thickness \\bf%.2f mm\\rm along n_k', ST), ...
      sprintf('      m: sensing plane, %.2f mm from the surface', H + ST / 2)};
    annotation(fig, 'textbox', [0.755 0.06 0.245 0.90], 'String', lines, 'Interpreter', 'tex', 'FontSize', FA - 3, ...
               'EdgeColor', [0.6 0.6 0.6], 'LineWidth', 1, 'VerticalAlignment', 'top', 'FitBoxToText', 'off');

    out = fullfile(OUTDIR, sprintf('sensor_geom_check_p%d.png', k));
    print(fig, out, '-dpng', '-r110');  close(fig);
    fprintf('wrote %s\n', out);
end

% =====================================================================================
function poly_(ax, P, col), fill(ax, P(1, :), P(2, :), col, 'EdgeColor', 'none'); end
function txt_(ax, P, s, fs, col)
    text(ax, P(1), P(2), s, 'HorizontalAlignment', 'center', 'FontSize', fs, 'FontWeight', 'bold', 'Color', col);
end
function sensor_(ax, S0, n, tg, SR, ST, col)
    R = S0 + [tg * SR, tg * SR + n * ST, -tg * SR + n * ST, -tg * SR, tg * SR];
    fill(ax, R(1, :), R(2, :), col, 'EdgeColor', 'k', 'LineWidth', 1.5);
end
function arrow_(ax, A, B, col)
    d = (B - A) / norm(B - A);  p = [-d(2); d(1)];  hl = 0.25 * norm(B - A);
    plot(ax, [A(1) B(1) - d(1) * hl], [A(2) B(2) - d(2) * hl], '-', 'Color', col, 'LineWidth', 4);
    Hh = [B, B - d * hl + p * hl * 0.45, B - d * hl - p * hl * 0.45];  fill(ax, Hh(1, :), Hh(2, :), col, 'EdgeColor', 'none');
end
function v = ternary_(c, a, b), if c, v = a; else, v = b; end, end
