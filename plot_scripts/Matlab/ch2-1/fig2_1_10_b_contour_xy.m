% FIG2_1_10_B_CONTOUR_XY  ||b|| map on the z = 0 (x-y) plane in front of the pole tip, ONE PNG PER POLE
%   (not merged yet, user 2026-12-02): (a) cylinder_sharp_tip  (b) cylinder_half_sharp_tip  (c) Slant_pole_block
%   (d) flat plate to follow after its solve/export.
%   Data  : D:\Maxwell_sim\Single_pole\export\<model>_cyl_L1\B_grad.fld  (Maxwell ExportOnGrid, B [T],
%           x in [-0.5, 0] mm, y in [-0.5, 0.5] mm, z = 0, step 0.005 mm; model frame: pole body along +x,
%           tip at the origin, calibration axis along -x).
%   Frame : x mirrored for display (points along +x), as in Fig. 2.5 (fig2_1_5_calib_points.m).
%   Range : only x >= 0.01 mm is drawn (grid points at x = 0 lie on the steel tip surface and are mesh-dependent,
%           68-98 mT; same 0.01 mm offset as the calibration points). The x = 0.01 mm column is placed at the
%           frame edge and labelled 0, i.e. axis x' = x - 0.01 mm; frame x' = [0, 0.49], the 0.49 tick
%           labelled 0.5 (user 2026-12-02).
%   Colour: log10 ||b||, jet; each PNG uses the min / max of its OWN drawn data, two decimals (user 2026-12-02);
%           colour-bar ticks labelled in mT.
%   Output: thesis/figures/ch2/ch2-1/fig2-1-10_b_contour_xy[_fine]_<a|b|c>.png  (see CASE below)
%   Style : FEM_sim .claude/rules/figure-style.md.

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
OUTDIR = fullfile(fileparts(fileparts(fileparts(HERE))), 'figures', 'ch2', 'ch2-1');
EXPD   = 'D:\Maxwell_sim\Single_pole\export';
MODELS = {'cylinder_sharp_tip', 'a', '_cyl_L1'; 'cylinder_half_sharp_tip', 'b', '_cyl_L1'; 'Slant_pole_block', 'c', '_cyl_L1'; ...
          'Flat_pole_block', 'd', '_cyl'};   % (d) flat plate, plane z = -1.5 (mid-plane, through the calibration axis), L0 (user 2026-12-03)
% CASE 'wide': B_grad.fld, 0.5 mm window, 0.005 mm grid (NOTE 2026-12-02: that file was overwritten by a coarse
%              0.05 mm export -- re-export x[-0.5,0] y[-0.5,0.5] before re-running 'wide')
% CASE 'fine': B_grad_fine.fld (export.py box=-0.5:-0.001:-0.5:0.5:0:0 step=0.001), 0.5 mm window, 0.001 mm grid
CASE = 'fine';
switch CASE
    case 'wide'
        FNAME = 'B_grad.fld';  XMIN = 0.01;  XE = 0.5;  YL = 0.5;  SUF = '';
        XT = [0:0.1:0.4, XE - XMIN];  XTL = {'0', '0.1', '0.2', '0.3', '0.4', '0.5'};  YT = [-0.25 0 0.25];
    case 'fine'
        FNAME = 'B_grad_fine.fld';  XMIN = 0.006;  XE = 0.5;  YL = 0.5;  SUF = '_fine';   % start 0.006 mm: x <= 0.005 mesh-noisy (user 2026-12-02)
        XT = [0:0.1:0.4, XE - XMIN];  XTL = {'0', '0.1', '0.2', '0.3', '0.4', '0.5'};  YT = [-0.25 0 0.25];
end

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;
W  = 14.5;
AXP = [0.21 0.22 0.50 0.50];                                      % square frame (user 2026-12-02); left 0.21 so the colour-bar title fits

% ---- data ----
D = struct('Xd', {}, 'ys', {}, 'Bg', {});
for im = 1:size(MODELS, 1)
    MODEL = MODELS{im, 1};
    fid = fopen(fullfile(EXPD, [MODEL MODELS{im, 3}], FNAME));
    C = textscan(fid, '%f %f %f %f %f %f', 'HeaderLines', 2);  fclose(fid);
    d = [C{:}];
    xs = unique(d(:, 1));  ys = unique(d(:, 2));
    B  = 1e3 * sqrt(sum(d(:, 4:6).^2, 2));                       % ||b|| [mT]
    [~, ix] = ismember(d(:, 1), xs);  [~, iy] = ismember(d(:, 2), ys);
    Bg = accumarray([iy ix], B, [numel(ys) numel(xs)], [], NaN); % rows = y, cols = x
    Xd = -xs';                                                    % display x (mirrored)
    keep = Xd >= XMIN - 1e-9;                                     % drop the x = 0 column (steel surface)
    D(im).Xd = Xd(keep) - XMIN;  D(im).ys = ys;  D(im).Bg = Bg(:, keep);
    fprintf('%-24s drawn ||b|| %.2f ... %.2f mT\n', MODEL, min(D(im).Bg(:)), max(D(im).Bg(:)));
end
SHARED = true;                                                   % true: one colour range for all PNGs (user trying, 2026-12-02)
allB = cell2mat(arrayfun(@(s) s.Bg(:), D(:), 'UniformOutput', false));
for im = 1:size(MODELS, 1)
    TAG = MODELS{im, 2};  Xd = D(im).Xd;  ys = D(im).ys;  Bg = D(im).Bg;
    if SHARED, Bc = allB; else, Bc = Bg(:); end
    lo = floor(min(Bc) * 100) / 100;  hi = round(max(Bc) * 100) / 100;   % min / max, two decimals (user 2026-12-02)

    % ---- figure ----
    fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
    ax = axes(fig, 'Units', 'normalized', 'Position', AXP);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
    hold(ax, 'on');
    contourf(ax, Xd, ys, log10(Bg), linspace(log10(lo), log10(hi), 64), 'LineStyle', 'none');
    colormap(ax, jet(256));  clim(ax, log10([lo hi]));
    xlim(ax, [0 XE - XMIN]);  ylim(ax, [-YL YL]);                % last data column labelled XE (user 2026-12-02)
    set(ax, 'XTick', XT, 'XTickLabel', XTL, ...
        'XTickLabelRotation', 0, 'YTick', YT, 'FontSize', FS, ...
        'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', 'TickDir', 'in', ...
        'TickLength', [0.02 0.02]);
    xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, '$y$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);

    cb = colorbar(ax, 'eastoutside');
    nice = [1 2 3 5 10 20 30 50 100 200 300];                     % middle ticks: nice values well inside (lo, hi)
    mid = nice(nice > lo * 1.5 & nice < hi / 1.5);
    if numel(mid) > 3, mid = mid(round(linspace(1, numel(mid), 3))); end
    tk = [lo, mid, hi];
    cb.Ticks = log10(tk);  cb.TickLabels = arrayfun(@(v) num2str(v), tk, 'UniformOutput', false);
    cb.LineWidth = LWBOX;  cb.FontSize = FS;  cb.FontWeight = 'bold';
    cb.Label.String = '$\|\mathbf{b}\|$ (mT)';  cb.Label.Interpreter = 'latex';  cb.Label.FontSize = FSLAB;
    ax.Position = AXP;                                            % keep axes size after the colour bar
    cb.Position(1) = AXP(1) + AXP(3) + 0.025;

    fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
    out = fullfile(OUTDIR, ['fig2-1-10_b_contour_xy' SUF '_' TAG '.png']);
    print(fig, out, '-dpng', '-r150');
    close(fig);
    fprintf('wrote %s\n', out);
end

% =====================================================================================
% MERGED figure (user 2026-12-02): 2 x 2, (a)(b) top, (c) bottom left, bottom right empty for (d);
% one shared colour bar (min / max of all panels). Written twice: log and linear colour scale, for comparison.
%   Output: fig2-1-10_b_contour_xy<SUF>_merged_log.png / _merged_lin.png   (layout as fig2_1_8_b_arrows.m)
GRID = {'a', 'b'; 'c', 'd'};
AXPOS = [0.215 0.160 0.700 0.700];  BOXW = AXPOS(3) * W;
% [MODIFIED 2026-12-07 user] thesis-wide panel spacing at \includegraphics width 1.0\textwidth:
%   horizontal blank between columns = 3.3 mm, vertical blank between rows = 5.4 mm on the page.
%   DCW / DCH [in] widen/narrow the column / row cells; values from gap measurements of the output.
%   [FIX 2026-12-07] DCW now changes ONLY the step between columns (x0 = (c-1)*(CW+DCW)), so the outer
%   right margin is unchanged (shrinking CW itself clipped the right-most tick label).
DCW = -0.1373;  DCH = 0.1421;    % measured 3.88 / 4.73 mm -> 3.3 / 5.4 mm (same layout as fig2_1_8)
CW = W;  CAPH = 1.3;  CH = 13.3 + CAPH + DCH;  CBW = 4.2;
lo = floor(min(allB) * 100) / 100;  hi = round(max(allB) * 100) / 100;
for SCALE = {'log', 'lin'}
    sc = SCALE{1};
    if strcmp(sc, 'log'), f = @log10; else, f = @(v) v; end
    [nr, nc] = size(GRID);
    WG = nc * CW + (nc - 1) * DCW + CBW;  HG = nr * CH;
    fig = figure('Units', 'inches', 'Position', [1 1 WG HG], 'Color', 'w', 'Visible', 'off');
    for r = 1:nr
        for c = 1:nc
            t = GRID{r, c};
            if isempty(t), continue; end
            im = find(strcmp(MODELS(:, 2), t));
            x0 = (c - 1) * (CW + DCW) + AXPOS(1) * W;  y0 = (nr - r) * CH + CAPH + AXPOS(2) * W;
            ax = axes(fig, 'Units', 'normalized', 'Position', [x0 / WG, y0 / HG, BOXW / WG, BOXW / HG]);
            ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
            contourf(ax, D(im).Xd, D(im).ys, f(D(im).Bg), linspace(f(lo), f(hi), 64), 'LineStyle', 'none');
            colormap(ax, jet(256));  clim(ax, f([lo hi]));
            xlim(ax, [0 XE - XMIN]);  ylim(ax, [-YL YL]);
            set(ax, 'XTick', XT, 'XTickLabel', XTL, 'XTickLabelRotation', 0, 'YTick', YT, 'FontSize', FS, ...
                'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', 'TickDir', 'in', ...
                'TickLength', [0.02 0.02]);
            xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
            ylabel(ax, '$y$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
            yc = -YL - (AXPOS(2) * W + CAPH * 0.45) / BOXW * 2 * YL;
            text(ax, (XE - XMIN) / 2, yc, ['(' t ')'], 'Interpreter', 'latex', 'FontSize', FSLAB, ...
                 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Clipping', 'off');
        end
    end
    axc = axes(fig, 'Units', 'normalized', 'Position', [(nc * CW + (nc - 1) * DCW + 0.2) / WG, (CAPH + AXPOS(2) * W) / HG, 0.01, 0.01], 'Visible', 'off');
    colormap(axc, jet(256));  clim(axc, f([lo hi]));
    cb = colorbar(axc, 'Units', 'normalized');
    cb.Position = [(nc * CW + (nc - 1) * DCW + 0.35) / WG, (CAPH + AXPOS(2) * W) / HG, 0.55 / WG, ((nr - 1) * CH + BOXW) / HG];
    if strcmp(sc, 'log')
        tk = [lo, 3 10 30, hi];
    else
        tk = [lo, 10 20 30 40, hi];
    end
    cb.Limits = f([lo hi]);  cb.Ticks = f(tk);
    cb.TickLabels = arrayfun(@(v) num2str(v), tk, 'UniformOutput', false);
    cb.LineWidth = LWBOX;  cb.FontSize = FS;  cb.FontWeight = 'bold';
    cb.Label.Interpreter = 'latex';  cb.Label.String = '$\|\mathbf{b}\|$ (mT)';  cb.Label.FontSize = FSLAB;
    fig.PaperUnits = 'inches';  fig.PaperSize = [WG HG];  fig.PaperPosition = [0 0 WG HG];
    out = fullfile(OUTDIR, ['fig2-1-10_b_contour_xy' SUF '_merged_' sc '.png']);
    print(fig, out, '-dpng', '-r150');
    close(fig);
    fprintf('wrote %s\n', out);
end
