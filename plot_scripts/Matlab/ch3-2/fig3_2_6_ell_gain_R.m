% FIG3_2_6_ELL_GAIN_R  [ADDED 2026-12-11 user] Calibrated l_hat and BgI_hat vs. the radius r_w of the calibration sphere
%   (cf. reference paper Fig. 7(L)), single-parameter (blue) and eighteen-parameter (red) models.
%   Data : FEM_sim Flux/Maxwell utils/data/long2016_hexapole_halfcut/rms_ladder_R_sph06_fcons.mat
%          (utils/scripts/long2016_hexapole_halfcut/rms_ladder.m, OVR: VARIANT maxwell_sph06_0p01, RLIST [20:20:480 499] um,
%           FLUX_CONS true, TOLC 0.05, INF_SHIFT 1, CAL_RULE 'all_after'); every radius calibrated exactly as r_w = 150 um.
%   r_w = 0 : initial values, l_hat = l0 = 500 um and BgI_hat = 0 (user 2026-12-11).
%   r_w = 499 um is PLOTTED AT 500 (user 2026-12-11; 500 um itself fails: calibration points reach the pole tip).
%   Style: FEM_sim .claude/rules/figure-style.md (FS 60, FSLEG 45, LWBOX 5, square 14.5 in, three equally spaced ticks,
%          x ends labelled by text, y ends unlabelled, blue / red per rule 11, legend for two series).
%   Output: thesis/figures/ch3/ch3-2/fig3-2-6_{ell,gain}_R.png

if ~exist('DATA', 'var'), clear; end;  clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');
% [ADDED 2026-12-12 user] DATA = 'sph06_fcons' (thesis data) | 'b002_fcons' (b_0.02 + constraint, comparison) -> file suffix _b002
if ~exist('DATA', 'var'), DATA = 'sph06_fcons'; end
SFX = '';  if ~strcmp(DATA, 'sph06_fcons'), SFX = ['_' strrep(DATA, '_fcons', '')]; end
S = load(['G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell\utils\data\long2016_hexapole_halfcut\rms_ladder_R_' DATA '.mat']);
R = S.R_um(:);  R(abs(R - 499) < 1e-6) = 500;                 % 499 um drawn at 500 (user)
% [ADDED 2026-12-12 user] radii left out of the figure (step-25 sweep: r_w = 25 um removed)
if ~exist('RDROP', 'var'), RDROP = []; end
kp = ~ismember(round(R), RDROP);
R = [0; R(kp)];
L = [500 500; S.l_hat(kp, :) * 1e6];                            % [single eighteen] um
G = [0 0; S.gI(kp, :)];                                         % mT/A
fprintf('R: %s\n', mat2str(R'));

% ---- style ----
FS = 60;  FSLEG = 45;  FSLAB = FS;  LWBOX = 5.0;  W = 14.5;  MS = 20;
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];
AXPOS = [0.215 0.175 0.700 0.725];
XL = [0 500];  XT = [100 200 300 400];   % [2026-12-11 user] same horizontal scale as the reference paper Fig. 7(L)
NAMES = {'Single-parameter', 'Eighteen-parameter'};

DAT = {L, '$\hat{\ell}$ ($\mu$m)', 'ell';  G, '${}^{B}\hat{g}_{I}$ (mT/A)', 'gain'};
YFIX = {[500 1000], [0 12]};   % [2026-12-11 user] l_hat axis starts at 500
YTK  = {600:100:900, [3 6 9]};   % [2026-12-11] fixed frames (automatic band gave [200 1000] / [-4 12])
for q = 1:2
    Y = DAT{q, 1};
    yl = YFIX{q};  yt = YTK{q};
    fig = figure('Units', 'inches', 'Position', [1 1 W W], 'Color', 'w', 'Visible', 'off');
    ax = axes(fig, 'Units', 'normalized', 'Position', AXPOS);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
    hold(ax, 'on');
    h1 = plot(ax, R, Y(:, 1), 'o', 'MarkerSize', MS, 'MarkerFaceColor', CB, 'MarkerEdgeColor', CB, 'LineStyle', 'none');
    h2 = plot(ax, R, Y(:, 2), 'o', 'MarkerSize', MS, 'MarkerFaceColor', CR, 'MarkerEdgeColor', CR, ...
              'LineStyle', 'none');                     % [2026-12-11 user] red filled points
    xlim(ax, XL);  ylim(ax, yl);
    set(ax, 'XTick', XT, 'YTick', yt, 'XTickLabel', compose('%g', XT), 'YTickLabel', compose('%g', yt), ...
        'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', ...
        'TickDir', 'in', 'TickLength', [0.02 0.02], 'Clipping', 'off');
    ytx = yl(1) - 0.064 * diff(yl);
    for xv = XL
        text(ax, xv, ytx, sprintf('%g', xv), 'HorizontalAlignment', 'center', 'FontSize', FS, ...
             'FontWeight', 'bold', 'Clipping', 'off');
    end
    xlabel(ax, 'Calibration radius $r_w$ ($\mu$m)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, DAT{q, 2}, 'Interpreter', 'latex', 'FontSize', FSLAB);
    lg = legend(ax, [h1 h2], NAMES, 'Location', 'northoutside', 'FontSize', FSLEG, 'FontWeight', 'bold', ...
                'NumColumns', 1);
    lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
    fig.PaperUnits = 'inches';  fig.PaperSize = [W W];  fig.PaperPosition = [0 0 W W];
    out = fullfile(OUTDIR, sprintf('fig3-2-6_%s_R%s.png', DAT{q, 3}, SFX));
    print(fig, out, '-dpng', '-r150');  close(fig);
    fprintf('wrote %s | data %.3f .. %.3f | ylim [%g %g] ticks %s\n', out, min(Y(:)), max(Y(:)), yl, mat2str(yt));
end

% ---- [ADDED 2026-12-12 user] combined figure: (a) l_hat and (b) BgI_hat side by side, one shared legend on top ----
%   each panel keeps the square axes of the single figures (10.15 in, FS 60); legend horizontal above both panels.
WC = 29;  HC = 15.5;  AW = 0.700 * W;                         % canvas [in], axes side [in] (= single-figure axes)
% [MODIFIED 2026-12-12 user] thesis rule 3: ink gap between (a) and (b) = 3.3 mm at 1.0\textwidth -> DCW [in] tuned
if ~exist('DCW', 'var'), DCW = 3.947; end   % measured 3.29 mm at \textwidth (2026-12-12)
X0 = [3.1, 3.1 + AW + DCW];  Y0 = 3.2;  WC = X0(2) + AW + 1.0;  HC = 16.2;   % Y0 raised for the (a)/(b) labels
fig = figure('Units', 'inches', 'Position', [0.5 0.5 WC HC], 'Color', 'w', 'Visible', 'off');
hh = gobjects(1, 2);  AXS = gobjects(1, 2);
for q = 1:2
    Y = DAT{q, 1};  yl = YFIX{q};  yt = YTK{q};
    ax = axes(fig, 'Units', 'inches', 'Position', [X0(q) Y0 AW AW]);  AXS(q) = ax;
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);
    hold(ax, 'on');
    h1 = plot(ax, R, Y(:, 1), 'o', 'MarkerSize', MS, 'MarkerFaceColor', CB, 'MarkerEdgeColor', CB, 'LineStyle', 'none');
    h2 = plot(ax, R, Y(:, 2), 'o', 'MarkerSize', MS, 'MarkerFaceColor', CR, 'MarkerEdgeColor', CR, 'LineStyle', 'none');
    xlim(ax, XL);  ylim(ax, yl);
    set(ax, 'XTick', XT, 'YTick', yt, 'XTickLabel', compose('%g', XT), 'YTickLabel', compose('%g', yt), ...
        'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, 'Box', 'on', 'Layer', 'top', ...
        'TickDir', 'in', 'TickLength', [0.02 0.02], 'Clipping', 'off');
    ytx = yl(1) - 0.064 * diff(yl);
    for xv = XL
        text(ax, xv, ytx, sprintf('%g', xv), 'HorizontalAlignment', 'center', 'FontSize', FS, ...
             'FontWeight', 'bold', 'Clipping', 'off');
    end
    xlabel(ax, 'Calibration radius $r_w$ ($\mu$m)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, DAT{q, 2}, 'Interpreter', 'latex', 'FontSize', FSLAB);
    text(ax, 0.5, -(Y0 - 0.55) / AW, ['(' char('a' + q - 1) ')'], 'Units', 'normalized', 'Interpreter', 'latex', ...
         'FontSize', FSLAB, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Clipping', 'off');   % [ADDED 2026-12-12] subfigure labels
    if q == 1, hh = [h1 h2]; end
end
% [ADDED 2026-12-12] thesis rule 3: y-axis titles at the same distance from both boxes (left-most automatic position)
drawnow;  YLX = zeros(1, 2);
for q = 1:2, AXS(q).YLabel.Units = 'normalized';  YLX(q) = AXS(q).YLabel.Position(1); end
for q = 1:2, AXS(q).YLabel.Position(1) = min(YLX); end
lg = legend(ax, hh, NAMES, 'Orientation', 'horizontal', 'FontSize', FSLEG, 'FontWeight', 'bold');
lg.LineWidth = LWBOX;  lg.ItemTokenSize = [55 25];
lg.Units = 'inches';  lp = lg.Position;
lg.Position = [(X0(1) + X0(2) + AW - lp(3)) / 2, Y0 + AW + 0.45, lp(3), lp(4)];   % [MODIFIED 2026-12-12 user] centred on the span of the two boxes
fig.PaperUnits = 'inches';  fig.PaperSize = [WC HC];  fig.PaperPosition = [0 0 WC HC];
out = fullfile(OUTDIR, sprintf('fig3-2-6_ell_gain_R%s.png', SFX));
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('wrote %s\n', out);

% =====================================================================================
function [yl, tk] = ylim_band_(lo, hi)
% Three equally spaced ticks, gap to both frame edges = one step; tightest frame enclosing [lo, hi] (3 % margin).
    mg = 0.03 * (hi - lo);   e = floor(log10((hi - lo) / 4));
    best = inf;   yl = [];   tk = [];
    for ee = e-1:e+1
        for c = [1 2 2.5 3 4 5 6 8]
            s = c * 10^ee;
            for y0 = (floor((lo - mg)/s) - 4 : floor((lo - mg)/s)) * s
                if y0 > lo - mg || y0 + 4*s < hi + mg, continue; end
                if 4*s < best - 1e-12, best = 4*s;  yl = [y0, y0 + 4*s];  tk = y0 + (1:3)*s; end
            end
        end
    end
end
