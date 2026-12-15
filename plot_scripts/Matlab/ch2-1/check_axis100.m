% CHECK_AXIS100  Check plots of the axis points exported from Maxwell (Fields Calculator, points file)
%   with the single-charge fit of Sec. 2.1.3 (centre-origin form, user 2026-11-29).
%   Data  : D:\Maxwell_sim\Single_pole\export\<CASE>\B.fld  (x y z [mm], Bx By Bz [T], model frame: tip at 0,
%           pole body +x, points at x_model = -0.01 ... -1 mm, step 0.01 mm = axis_100.pts).
%   Frame : thesis frame, origin at the workspace centre, tip at x = -l_o = -0.5 mm, pole body toward -x:
%           x = -x_model - l_o, b_x = -Bx_model [mT].
%   Points: first NFIT = 50 points (tip distance 0.01 ... 0.50 mm  ->  x = -0.49 ... 0 mm).
%   Fit   : b_x = g_c * I / (x/l_hat + 1)^2, I = 1 A; l_hat = centre-to-charge distance [mm],
%           g_c = model field at the centre [mT/A]; g_c in closed form for fixed l_hat, l_hat by 1-D search,
%           cost J = sum_i (b_x,i - bhat_x,i)^2.
%   Output: thesis/figures/ch2/ch2-1/check_axis100_<CASE>.png  (FEM b_x + fit, fitted range only)
%   Style : FEM_sim .claude/rules/figure-style.md (FS 60, LWBOX 5, square panel, hollow circles, legend).

clear; clc;
CASES = {'cylinder_sharp_tip_cyl', 'cylinder_half_sharp_tip_cyl', 'Flat_pole_block_cyl', 'Step_pole_block_cyl'};
HERE  = fileparts(mfilename('fullpath'));
FIGD  = fullfile(fileparts(fileparts(fileparts(HERE))), 'figures', 'ch2', 'ch2-1');
LO    = 0.5;                                     % l_o [mm], tip-to-centre distance
NFIT  = 50;
fprintf('%-30s %10s %12s %12s %12s %12s %10s\n', 'case', 'l_hat[um]', 'g_c[mT/A]', 'bFEM(0)[mT]', ...
        'RMS[mT]', 'maxErr[mT]', 'max|bz|/bx');
for kc = 1:numel(CASES)
    run_case_(CASES{kc}, FIGD, LO, NFIT);
end

% =====================================================================================
function run_case_(CASE, FIGD, LO, NFIT)
    FLD = fullfile('D:\Maxwell_sim\Single_pole\export', CASE, 'B.fld');
    fid = fopen(FLD, 'r');  assert(fid > 0, 'cannot open %s', FLD);
    fgetl(fid); fgetl(fid);
    C = textscan(fid, '%f %f %f %f %f %f', 'CollectOutput', true);  fclose(fid);
    D = sortrows(C{1}, -1);                          % x_model from -0.01 to -1
    assert(size(D, 1) == 100, 'expected 100 points, got %d', size(D, 1));
    D  = D(1:NFIT, :);
    x  = -D(:, 1) - LO;                              % thesis frame, -0.49 ... 0
    bx = -D(:, 4) * 1e3;                             % [mT]
    bz =  D(:, 6) * 1e3;

    s_ = @(l) 1 ./ (x / l + 1).^2;
    g_ = @(l) sum(s_(l) .* bx) / sum(s_(l).^2);
    J_ = @(l) sum((bx - g_(l) * s_(l)).^2);
    L  = logspace(log10(LO) + 1e-6, 1, 2001);        % l_hat > l_o (charge inside the pole)
    [~, k0] = min(arrayfun(J_, L));
    l1 = exp(fminbnd(@(u) J_(exp(u)), log(L(max(k0-1,1))), log(L(min(k0+1,end))), optimset('TolX', 1e-12)));
    g1 = g_(l1);
    e  = bx - g1 * s_(l1);
    [~, i0] = min(abs(x));
    fprintf('%-30s %10.2f %12.4f %12.4f %12.4f %12.4f %10.3f\n', CASE, l1*1e3, g1, bx(i0), ...
            sqrt(mean(e.^2)), max(abs(e)), max(abs(bz) ./ abs(bx)));

    xf = linspace(-LO, 0, 600)';
    plot_(x, bx, xf, g1 ./ (xf / l1 + 1).^2, 'Single-charge model', fullfile(FIGD, ['check_axis100_' CASE '.png']));
end

function plot_(x, bx, xf, yf, lbl, out)
% One square panel: FEM b_x (hollow circles) + model b_x (red line), figure-style.md.
    FS = 60;  FSLAB = FS;  FSLEG = 45;  LWBOX = 5.0;  MS = 16;  LWM = 2.0;  LWFIT = 4.0;
    CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];
    W = 14.5;  AXPOS = [0.215 0.160 0.700 0.700];
    fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
    ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
    plot(ax, x, bx, 'o', 'MarkerSize', MS, 'MarkerFaceColor', 'none', 'MarkerEdgeColor', CB, 'LineWidth', LWM);
    hm = plot(ax, xf, yf, '-', 'Color', CR, 'LineWidth', LWFIT);
    hl = plot(ax, NaN, NaN, 'o', 'MarkerSize', MS, 'MarkerFaceColor', 'none', 'MarkerEdgeColor', CB, 'LineWidth', LWM);
    lg = legend(ax, [hl, hm], {'FEM', lbl}, 'Location', 'northwest', 'FontSize', FSLEG, 'FontWeight', 'bold');
    lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
    [ylo, yhi, ytk] = yaxis_([bx; yf]);
    xlim(ax, [-0.5 0]);  ylim(ax, [ylo yhi]);
    set(ax, 'XTick', -0.4:0.1:-0.1, 'YTick', ytk, 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, ...
        'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
    yt = ylo - 0.064 * (yhi - ylo);
    text(ax, -0.5, yt, '-0.5', 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
    text(ax, 0, yt, '0', 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
    xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, '$b_x$ (mT)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
    print(fig, out, '-dpng', '-r150');  close(fig);
end

function [lo, hi, tk] = yaxis_(v)
% Three equal ticks inside [lo, hi] = [lo, lo + 4s] (rule 5); ends not labelled (rule 4); 2 % margin.
    vmin = min(v);  vmax = max(v);  pad = 0.02 * (vmax - vmin);
    if vmin > 0 && vmin < 0.25 * vmax, a = 0; else, a = vmin - pad; end
    b = vmax + pad;
    e = 10^floor(log10((b - a) / 4));
    for m = [1 2 2.5 5 10 20]
        s = m * e;  lo = floor(a / s) * s;
        if lo + 4 * s >= b, break; end
    end
    e2 = e / 10;  s2 = ceil((b - a) / 4 / e2) * e2;
    while floor(a / s2) * s2 + 4 * s2 < b, s2 = s2 + e2; end
    if s > 1.2 * s2, s = s2; lo = floor(a / s) * s; end
    hi = lo + 4 * s;  tk = lo + s * (1:3);
end
