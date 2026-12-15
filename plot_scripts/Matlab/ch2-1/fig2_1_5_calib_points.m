% FIG2_1_5_CALIB_POINTS  Fig. 2.5: pole outline (x-z section, y = 0) and the calibration points on the
%   pole axis for the four Single_pole cases, 2 x 2 array (a)-(d) as in Fig. 2.4 (2026-11-29, was six).
%   Points: thesis Eq. (2.15), x_i = 0.01 + (i-1)*dx mm, dx = 0.01 mm, N_c = 50 (0.01 ... 0.50 mm, all drawn; 2026-11-29).
%   Data  : pole outlines (y = 0 section, true dimensions, user 2026-11-29) built here from the CAD parameters
%           of D:\Maxwell_sim\Single_pole\scripts\analytic_poles.py (tip sphere R 0.04 mm tangent to the cone
%           r = A + B x) and step05.py (plate 3 mm thick, step: half thickness over the first 3 mm); x, z in um,
%           model frame (pole body +x), z measured from the calibration axis (cylinders: axis z = 0;
%           plates: axis z = -1.5 mm = plate mid-plane = step tread).
%   Frame : x mirrored for display (pole on -x, points along +x), as in FEM_sim plot/Single_pole/pole_xz.m,
%           whose layout and style this script follows.
%   Output: thesis/figures/ch2/ch2-1/fig2-1-5_calib_points.png
%   Style : FEM_sim .claude/rules/figure-style.md.

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
OUTDIR = fullfile(fileparts(fileparts(fileparts(HERE))), 'figures', 'ch2', 'ch2-1');
S.pole = pole_outlines_();

% ---- calibration points (Eq. 2.15), model frame [um] ----
DX = 10;  NC = 50;  S.x_cal = -(10 + (0:NC-1) * DX);  S.z_cal = zeros(1, NC);

% ---- style (figure-style.md) ----
C.FS = 60;  C.FSLEG = 45;  C.FSLAB = C.FS;
C.LWBOX = 5.0;  C.LWPOLE = 3.0;  C.MS = 24;  C.MSMIN = 3;   % MSMIN: dense points still visible
C.CB = [0.05 0.10 0.95];
C.CPOLE = [0.62 0.62 0.66];
W  = 14.5;
C.UM2MM = 1e-3;
C.TKX = [-0.5 0];  C.LIMX = [-1 0.5];          % x window ends at the last calibration point (user 2026-11-29)
C.TK = [-0.5 0 0.5];  C.LIM = [-0.75 0.75];   % cylinder z window: same 1.5 mm span as x (equal aspect)
C.TKZP = [-1 0 1];  C.STZP = 1;
C.PLATE = {'plate', 'step_plate', 'cut_plate'};   % slant_plate has its own window (see draw_panel_)
C.SX = -1;
C.TKXS = [-3 -1.5];   % no 0 tick: it would overlap the 0.5 end label (user 2026-11-29)
C.LIMXS = [-4.5 0.5];   % step panel: riser at x = -3 mm
AXPOS = [0.215 0.160 0.700 0.700];
C.BOXW = AXPOS(3) * W;
C.ZLGAP = 0.021;

GRID = {'cylinder_sharp_tip', 'cylinder_half_sharp_tip'; ...
        'Slant_pole_block',   'Flat_pole_block'};          % (c): 45-deg knife edge (2026-12-02); (d): flat plate replaces Step_pole_block (2026-12-02)
% [MODIFIED 2026-12-07 user] thesis-wide panel spacing at \includegraphics width 1.0\textwidth:
%   horizontal blank between columns = 3.3 mm, vertical blank between rows = 5.4 mm on the page.
%   DCW / DCH [in] widen/narrow the column / row cells; values from gap measurements of the output.
%   [FIX 2026-12-07] DCW now changes ONLY the step between columns (x0 = (c-1)*(CW+DCW)), so the outer
%   right margin is unchanged (shrinking CW itself clipped the right-most tick label).
DCW = -0.7043;  DCH = -0.0332;   % measured 6.76 / 5.42 mm -> 3.3 / 5.4 mm
CW = W;  CAPH = 1.3;  CH = 13.3 + CAPH + DCH;  LH = 1.6;

[nr, nc] = size(GRID);
WG = nc * CW + (nc - 1) * DCW;  HG = nr * CH + LH;
fig = figure('Units', 'inches', 'Position', [1 1 WG HG], 'Color', 'w', 'Visible', 'off');
for r = 1:nr
    for c = 1:nc
        P  = S.pole(strcmp({S.pole.name}, GRID{r, c}));
        x0 = (c - 1) * (CW + DCW) + AXPOS(1) * W;
        y0 = (nr - r) * CH + CAPH + AXPOS(2) * W;
        ax = axes(fig, 'Units', 'normalized', 'Position', [x0 / WG, y0 / HG, C.BOXW / WG, C.BOXW / HG]);
        AX(r, c) = ax;                                          %#ok<SAGROW>
        [hp, hcl] = draw_panel_(ax, P, S, C);
        xl = ax.XLim;  zl = ax.YLim;
        zc = zl(1) - (AXPOS(2) * W + CAPH * 0.45) / C.BOXW * diff(zl);
        text(ax, mean(xl), zc, ['(' char('a' + (r - 1) * nc + c - 1) ')'], ...
             'Interpreter', 'latex', 'FontSize', C.FSLAB, ...
             'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Clipping', 'off');
        if r == 1 && c == 1, hleg = [hp, hcl]; axleg = ax; end
    end
end
% [ADDED 2026-12-07 user] y-axis titles at the same distance from every box (left-most automatic position)
drawnow;
YLX = zeros(size(AX));
for k = 1:numel(AX), AX(k).YLabel.Units = 'normalized';  YLX(k) = AX(k).YLabel.Position(1); end
for k = 1:numel(AX), p = AX(k).YLabel.Position;  p(1) = min(YLX(:));  AX(k).YLabel.Position = p; end
fprintf('ylabel x (box units) before: %s -> all %.4f\n', mat2str(YLX(:)', 4), min(YLX(:)));
lg = legend(axleg, hleg, {'Pole', 'Calibration points'}, 'NumColumns', 2, ...
            'FontSize', C.FSLEG, 'FontWeight', 'bold');
lg.LineWidth = C.LWBOX;  lg.ItemTokenSize = [55 25];
lg.Units = 'normalized';
lg.Position(1) = (1 - lg.Position(3)) / 2;
lg.Position(2) = (nr * CH + LH / 2) / HG - lg.Position(4) / 2;
fig.PaperUnits = 'inches';  fig.PaperSize = [WG HG];  fig.PaperPosition = [0 0 WG HG];
out = fullfile(OUTDIR, 'fig2-1-5_calib_points.png');
print(fig, out, '-dpng', '-r150');
close(fig);
fprintf('wrote %s\n', out);

% =====================================================================================
function P = pole_outlines_()
% y = 0 sections of the four poles (true dimensions), model frame [um]: x into the pole, z from the axis.
    A = 0.032686;  B = 0.203302;  RT = 0.04;  XE = 10;          % [mm]; XE: outline end (outside every window)
    T = 1.5;  LS = 3.0;                                          % plate half thickness, step length [mm]
    n = hypot(1, B);  f = (A + B * RT) / n;
    xt = RT - f * B / n;  rt = f / n;                            % tangent point of the cone on the tip sphere
    th = linspace(pi, atan2(rt, xt - RT), 60);                   % arc from the tip (0, 0) to the tangent point
    xu = [RT + RT * cos(th), XE];  zu = [RT * sin(th), A + B * XE];   % upper half of the cone section
    P(1) = mk_('cylinder_sharp_tip',      'cone',       [xu, fliplr(xu)],  [zu, -fliplr(zu)]);
    P(2) = mk_('cylinder_half_sharp_tip', 'half_cone',  [xu, XE, 0],       [-zu, 0, 0]);
    % flat plate, calibration axis on the mid-plane (axis z = 0 = plate mid-thickness, plate z = -1.5 .. 1.5 mm; user 2026-12-03)
    P(3) = mk_('Flat_pole_block',         'plate',      [0 XE XE 0],       [-T -T T T]);
    P(4) = mk_('Step_pole_block',         'step_plate', [0 XE XE LS LS 0], [-T -T T T 0 0]);
    % 45-deg knife edge (cad/Slant_pole_block.STEP): y = 0 section = plate z = -3 .. 0 mm whose front is the
    % edge line x = -z; calibration axis on the top face through the foremost point (axis z = 0 = plate top)
    P(5) = mk_('Slant_pole_block',        'slant_plate', [0 XE XE 2*T],    [0 0 -2*T -2*T]);
end

function p = mk_(name, shape, x, z)
    p = struct('name', name, 'shape', shape, 'x', 1e3 * x, 'z', 1e3 * z);
end

function [hp, hcl] = draw_panel_(ax, P, S, C)
% Same panel as FEM_sim plot/Single_pole/pole_xz.m (outline, points, axes styling); points from S.x_cal.
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
    hold(ax, 'on');
    hp = patch(ax, C.SX * P.x * C.UM2MM, P.z * C.UM2MM, C.CPOLE, 'EdgeColor', 'k', 'LineWidth', C.LWPOLE);
    if ismember(P.shape, {'step_plate', 'slant_plate'})      % plate_top (flat, d) uses the cylinder window [-1, 0.5] (user 2026-12-02)
        tkx = C.TKXS;  limx = C.LIMXS;
    else
        tkx = C.TKX;   limx = C.LIMX;
    end
    xc  = C.SX * S.x_cal * C.UM2MM;
    dpt = min(abs(diff(xc))) / diff(limx) * C.BOXW * 72;      % point spacing on the canvas [pt]
    ms  = max(C.MSMIN, min(C.MS, 0.8 * dpt));
    plot(ax, xc, S.z_cal * C.UM2MM, 'o', 'MarkerSize', ms, 'MarkerFaceColor', C.CB, ...
         'MarkerEdgeColor', C.CB, 'LineWidth', 0.5, 'Clipping', 'off');
    hcl = plot(ax, NaN, NaN, 'o', 'MarkerSize', C.MS, 'MarkerFaceColor', C.CB, ...
               'MarkerEdgeColor', 'k', 'LineWidth', 2);
    if ismember(P.shape, {'slant_plate', 'plate_top'})       % (d) flat: x window [-1, 0.5] but z window as (c) (user 2026-12-02); whole 3 mm thickness + full 45-deg face,
        tkz = -3:0;  limz = [-4 1];                            % 5 mm x 5 mm window = equal aspect (user 2026-12-02)
    elseif ismember(P.shape, C.PLATE)
        tkz = C.TKZP;  limz = [C.TKZP(1) - C.STZP, C.TKZP(end) + C.STZP];
    else
        tkz = C.TK;    limz = C.LIM;
    end
    tkz = tkz(tkz ~= 0);
    xlim(ax, limx);  ylim(ax, limz);
    set(ax, 'XTick', tkx, 'YTick', tkz, 'FontSize', C.FS, 'FontWeight', 'bold', ...
        'LineWidth', C.LWBOX, 'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
    yt = limz(1) - 0.064 * diff(limz);
    text(ax, limx(1), yt, num2str(limx(1)), 'HorizontalAlignment', 'center', 'FontSize', C.FS, ...
         'FontWeight', 'bold', 'Clipping', 'off');
    text(ax, limx(2), yt, num2str(limx(2)), 'HorizontalAlignment', 'center', 'FontSize', C.FS, ...
         'FontWeight', 'bold', 'Clipping', 'off');
    text(ax, limx(1) - C.ZLGAP * diff(limx), 0, '0', 'HorizontalAlignment', 'right', ...
         'VerticalAlignment', 'middle', 'FontSize', C.FS, 'FontWeight', 'bold', 'Clipping', 'off');
    xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', C.FSLAB);
    ylabel(ax, '$z$ (mm)', 'Interpreter', 'latex', 'FontSize', C.FSLAB);
end
