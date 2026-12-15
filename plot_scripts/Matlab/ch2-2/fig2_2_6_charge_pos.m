% FIG2_2_6_CHARGE_POS  Calibrated magnetic-charge positions of the upper pole P2 and the lower pole P1
%   (thesis Sec. 2.3.5), side view of the y = 0 plane (Maxwell global axes, origin shifted to the
%   workspace centre), after the reference paper Fig. 5 (CalibrationPerformanceMeasure_rewrite.pdf):
%     left  panel: upper pole P2, coil 2 excited, charge q_{c_2};  right panel: lower pole P1, coil 1 excited, q_{c_1}
%     markers: single-parameter model (blue) and eighteen-parameter model (red); dashed line = actuator axis x_a
%   [MODIFIED 2026-12-09 user] arrow style = thesis Fig. 2.8 (plot_scripts/Matlab/ch2-1/fig2_1_8_b_arrows.m):
%     random-order greedy thinning (spacing RN of the box side), equal length 0.8 RN, open heads, every arrow
%     coloured by ||b|| (jet, shared limits = min/max of the drawn arrows, figure-style.md rule 14),
%     pole section filled light grey under the arrows, outline on top.
%   [MODIFIED 2026-12-09 user] horizontal axes start at 0: P2 x in [-1, 0], z in [0, 1]; P1 x in [0, 1], z in [-1, 0] mm.
%   Field : D:\Maxwell_sim\long2016_hexapole_halfcut\export\No gap\y0_plane\p<k>_y0.fld
%           (long_fei.aedt = b_0.02 solution, y = 0, x and z in [-1, 1] mm, 0.01 mm grid; scripts/post/export_y0_plane.py)
%   Charges: FEM_sim Flux/Maxwell data/long2016_hexapole_halfcut/.mat/
%           calib_current_maxwell_axshN55_R150_single.mat, calib_current_maxwell_axshN73_R150_eighteen.mat
%   Pole outlines: same geometry as FEM_sim Paper_figures/paper_fig_plot/plot/plot_circuit_side.m
%   [2026-12-11] now sph_0.6 field (export\No gap\sph_0.6\p<k>_y0.fld) and fcons N_c = 79 / 49 charges (see code)
%   Output: thesis/figures/ch3/ch3-2/fig2-2-6_charge_pos.png (two panels + one colour bar)

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
THESIS = fileparts(fileparts(fileparts(HERE)));
OUTDIR = fullfile(THESIS, 'figures', 'ch3', 'ch3-2');   % [2026-12-11] figures reorganised
% [MODIFIED 2026-12-11 user] sph_0.6 solution (long_fei_sphere0p6mm.aedt), scripts/post/export_y0_plane.py SRC = 'sph06'
FLD    = 'D:\Maxwell_sim\long2016_hexapole_halfcut\export\No gap\long_fei_sphere1mm_0p05';   % [2026-12-13 user] thesis data = 0.05 mm (long_fei_sphere1mm_0p05.aedt, variant maxwell_sph1mm_0p05)
% FLD  = 'D:\Maxwell_sim\long2016_hexapole_halfcut\export\No gap\y0_plane';   % [2026-12-12 user] back to b_0.02 (long_fei.aedt)
CAL    = 'G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell';
addpath(genpath(fullfile(CAL, 'function')), fullfile(CAL, 'common_path'));
c = model_config('long2016_hexapole_halfcut', 'tip40um');

% ---- style (as fig2_1_8_b_arrows.m) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  LWPOLE = 3.0;  LWA = 1.6;
CPOLE = [0.94 0.95 0.97];  CEDGE = [0.30 0.32 0.38];  AXC = [0.20 0.30 0.45];
RN = 0.019;  LA = 0.8 * RN;  HA = 0.35;  ANG = 25;  CMAP = jet(256);
% [ADDED 2026-12-13 user] background field from the sensor-region export (same nodes as fig3_2_11_sensor_field.m, so the two
%   colour bars agree): FIELD_SRC = 'sens' -> FLD\p<k>_sens.fld (0.05 mm grid, y = 0 nodes); 'y0' -> FLD\p<k>_y0.fld (0.01 mm).
%   0.05 mm grid in a 1 mm frame: RN = 0.06 thins the 21 x 21 nodes at random so the arrows do not form a lattice.
FIELD_SRC = 'wide';   % [2026-12-13 user] one y = 0 export shared with fig3_2_11_sensor_field.m: FLD\p<k>_y0_wide.fld
%   (x [-3, 4] mm, z [-14.82, -7.80] mm, 0.01 mm); colour limits = min / max of that whole plane over coils 1 and 2,
%   so the two figures carry identical colour bars ('sens' 0.05 mm was too sparse in a 1 mm frame).
if strcmp(FIELD_SRC, 'sens'), RN = 0.06;  LA = 0.6 * RN; end
CB = [0.05 0.10 0.95];  CR = [0.85 0.10 0.10];  MSQ = 24;
% [MODIFIED 2026-12-09 user] labels in Times, FSQ 85 (as Fig. 2.3); NO arrows are removed (user: clearing looked odd) --
%   readability comes from a white halo: the dashed x_a line sits on a wider white line, every label is drawn
%   eight times in white (offset HALO points) under the dark text.
FSQ = 85;  HALO = 3.0;  LWAX = 4.0;  LWHALO = 11;   % halo offset [pt]; dashed-line width; white under-line width
% panels: {pole, coil, XL, ZL, XT, ZT, label}
PAN = {2, 2, [-1 0], [0 1],  [-0.75 -0.5 -0.25], [0.25 0.5 0.75],    '{\itq}_{{\itc}_2}';
       1, 1, [0 1],  [-1 0], [0.25 0.5 0.75],    [-0.75 -0.5 -0.25], '{\itq}_{{\itc}_1}'};

% ---- charges (actuator frame -> global, relative to the workspace centre) [mm] ----
Ms = load(fullfile(CAL, 'data', 'long2016_hexapole_halfcut', '.mat', 'calib_current_maxwell_sph1mm_0p05_fcons_axshN43_R150_single.mat'), 'l_hat', 'e');   % [2026-12-13 user] thesis data = 0.05 mm (long_fei_sphere1mm_0p05.aedt, variant maxwell_sph1mm_0p05)   % [2026-12-12] b_0.02 + flux conservation, 10 % rule
Me = load(fullfile(CAL, 'data', 'long2016_hexapole_halfcut', '.mat', 'calib_current_maxwell_sph1mm_0p05_fcons_axshN55_R150_eighteen.mat'), 'l_hat', 'e');
qS = Ms.l_hat * 1e3 * (c.R_act.' * make_Pc_(Ms.e, c.Pc_base));
qE = Me.l_hat * 1e3 * (c.R_act.' * make_Pc_(Me.e, c.Pc_base));
xa = c.R_act(1, :).';
% label centres [mm]: q_{c_2} below-left of the pair (outside the pole), q_{c_1} midway between the two markers;
%   x_a above-left of the axis arrow head
LQ = cell(2, 1);  LX = cell(2, 1);
for k = 1:2
    p = PAN{k, 1};  qm = [mean([qS(1, p) qE(1, p)]); mean([qS(3, p) qE(3, p)])];
    if k == 1, LQ{k} = qm + [-0.08; -0.12]; else, LQ{k} = qm + [0.04; 0]; end   % [2026-12-09 user] q_{c_1} a little right
    % [MODIFIED 2026-12-09 user] x_a label close to the dashed line: 0.10 mm back from the head along the line,
    %   0.085 mm off the line (P2: above, P1: below, since q_{c_1} sits above the line)
    dd = xa([1 3]) / norm(xa([1 3]));  nn = [-dd(2); dd(1)];  if k == 2, nn = -nn; end
    LX{k} = axis_head_(xa([1 3]), PAN{k, 3}, PAN{k, 4}) - 0.10 * dd + 0.085 * nn;
end

% ---- fields: thinned arrows, sign (excited pole = source) ----
zc = c.SPH_OFST * 1e3;   D = cell(2, 1);   allB = [];
for k = 1:2
    p = PAN{k, 1};  XL = PAN{k, 3};  ZL = PAN{k, 4};
    if strcmp(FIELD_SRC, 'sens')
        Fs = import_maxwell_fld(fullfile(FLD, sprintf('p%d_sens.fld', PAN{k, 2})));   % [m], [T]
        sl = abs(Fs.y) < 1e-9;
        x = Fs.x(sl) * 1e3;  z = Fs.z(sl) * 1e3 - zc;  bx = Fs.bx(sl);  bz = Fs.bz(sl);
        bm = sqrt(Fs.bx(sl).^2 + Fs.by(sl).^2 + Fs.bz(sl).^2) * 1e3;   clear Fs
    else
        fn = 'p%d_y0.fld';  if strcmp(FIELD_SRC, 'wide'), fn = 'p%d_y0_wide.fld'; end
        A = readmatrix(fullfile(FLD, sprintf(fn, PAN{k, 2})), 'FileType', 'text', 'NumHeaderLines', 2);
        x = A(:, 1);  z = A(:, 3) - zc;  bx = A(:, 4);  bz = A(:, 6);  bm = sqrt(sum(A(:, 4:6).^2, 2)) * 1e3;
    end
    % [ADDED 2026-12-13 user] drop the single P1-tip surface node (0.410, -0.289) mm (2840.99 mT under coil 1) from the
    %   data of every coil, in both fig2_2_6_charge_pos.m and fig3_2_11_sensor_field.m, so the colour bars stay identical
    dropn = abs(x - 0.41) < 1e-6 & abs(z - (-0.289)) < 1e-3 & isempty(getenv('CB_LOG'));   % not in the log draft
    x = x(~dropn);  z = z(~dropn);  bx = bx(~dropn);  bz = bz(~dropn);  bm = bm(~dropn);

    tip = [c.pole_tip_x(p); c.pole_tip_z_wp(p)] * 1e3;   out = -tip / norm(tip);
    pr = tip + 0.05 * out;   [~, j0] = min(hypot(x - pr(1), z - pr(2)));
    s = sign([bx(j0) bz(j0)] * out);
    in = x >= XL(1) & x <= XL(2) & z >= ZL(1) & z <= ZL(2) & bm > 0;
    u = (x - XL(1)) / diff(XL);  v = (z - ZL(1)) / diff(ZL);
    % [MODIFIED 2026-12-13 user] thesis CLAUDE.md rule 3: colour limits = min / max of ALL nodes in the frames, the two
    %   extreme nodes are always drawn (the former "drop the tip-fillet arrow" step is removed).
    ii = find(in);  [~, imx] = max(bm(ii));  [~, imn] = min(bm(ii));
    keep = thin_(u, v, in, RN, 7, ii([imx imn]));
    [ox, oz] = pole_outline_(c, p);
    D{k} = struct('x', x(keep), 'z', z(keep), 'bx', s * bx(keep), 'bz', s * bz(keep), 'b', bm(keep), ...
                  'L', LA * ones(nnz(keep), 1), 'ox', ox, 'oz', oz);
    if strcmp(FIELD_SRC, 'wide'), allB = [allB; bm]; else, allB = [allB; bm(in)]; end   %#ok<AGROW> whole plane for 'wide'
    fprintf('P%d: %d grid pts -> %d arrows | sign %+d | ||b|| %.2f .. %.1f mT\n', p, numel(x), nnz(keep), s, ...
            min(bm(keep)), max(bm(keep)));
end
[clo, chi, ctk] = cbar_ticks_([min(allB) max(allB)]);
% [ADDED 2026-12-13 user] colour-bar ends = actual min / max, labels truncated (not rounded) to 2 decimals
mn = min(allB);  mx = max(allB);  clo = mn;  chi = mx;  st = ctk(3) - ctk(2);
mid = ctk(2:end-1);  mid = mid(mid - mn >= st/2 & mx - mid >= st/2);  ctk = [mn, mid, mx];
ctl = [{sprintf('%.2f', fix(mn*1e2)/1e2)}, arrayfun(@(t) sprintf('%g', t), mid, 'UniformOutput', false), {sprintf('%.2f', fix(mx*1e2)/1e2)}];

% [DRAFT 2026-12-13 user] CB_LOG set -> logarithmic colour scale between the actual min / max (no node dropped);
%   middle ticks = decades at least half a decade from both ends; colours computed on log10 ||b||
if ~isempty(getenv('CB_LOG'))
    dec = 10.^(ceil(log10(mn)):floor(log10(mx)));
    dec = dec(log10(dec) - log10(mn) >= 0.5 & log10(mx) - log10(dec) >= 0.5);
    ctl = [{sprintf('%.2f', fix(mn*1e2)/1e2)}, arrayfun(@(t) sprintf('%g', t), dec, 'UniformOutput', false), ...
           {sprintf('%.2f', fix(mx*1e2)/1e2)}];
    ctk = log10([mn dec mx]);  clo = log10(mn);  chi = log10(mx);
    for kk_ = 1:numel(D), D{kk_}.b = log10(D{kk_}.b); end
    fprintf('LOG colour scale: %s\n', strjoin(ctl, ' '));
end
fprintf('||b|| colour-bar range (FIELD_SRC %s): min %.6f, max %.6f mT\n', FIELD_SRC, mn, mx);

% ---- figure: two square panels + colour bar ----
W = 14.5;  AXPOS = [0.215 0.160 0.700 0.700];  BOXW = AXPOS(3) * W;  DCW = -0.1373;  CBW = 5.6;   % [2026-12-13] wider: 3-decimal colour-bar labels
WG = 2 * W + DCW + CBW;  HG = W;
fig = figure('Units', 'inches', 'Position', [0.5 0.5 WG HG], 'Color', 'w', 'Visible', 'off');
for k = 1:2
    S = D{k};  p = PAN{k, 1};  w = struct('lx', PAN{k, 3}, 'lz', PAN{k, 4});
    x0 = (k - 1) * (W + DCW) + AXPOS(1) * W;  y0 = AXPOS(2) * W;
    ax = axes(fig, 'Units', 'normalized', 'Position', [x0 / WG, y0 / HG, BOXW / WG, BOXW / HG]);
    ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
    patch(ax, S.ox, S.oz, CPOLE, 'EdgeColor', 'none');
    draw_arrows_(ax, S, w, HA, ANG, LWA, CMAP, clo, chi);
    patch(ax, S.ox, S.oz, 'k', 'FaceColor', 'none', 'EdgeColor', CEDGE, 'LineWidth', LWPOLE);
    axis_line_(ax, xa([1 3]), w.lx, w.lz, AXC, LWAX, LWHALO);
    plot(ax, qS(1, p), qS(3, p), 'o', 'MarkerSize', MSQ, 'MarkerFaceColor', CB, 'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
    plot(ax, qE(1, p), qE(3, p), 'o', 'MarkerSize', MSQ, 'MarkerFaceColor', CR, 'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
    halo_text_(ax, LQ{k}, PAN{k, 7}, FSQ, 'k', HALO, BOXW, w);
    halo_text_(ax, LX{k}, '{\itx}_{\ita}', FSQ, AXC, HALO, BOXW, w);
    fprintf('P%d charge [mm]: single (%.3f, %.3f) | eighteen (%.3f, %.3f, y %.4f)\n', ...
            p, qS(1, p), qS(3, p), qE(1, p), qE(3, p), qE(2, p));
    xlim(ax, w.lx);  ylim(ax, w.lz);
    set(ax, 'XTick', PAN{k, 5}, 'YTick', PAN{k, 6}, 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, ...
        'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
    yt = w.lz(1) - 0.064 * diff(w.lz);
    for xv = w.lx
        text(ax, xv, yt, num2str(xv), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
    end
    xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    ylabel(ax, '$z$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
    colormap(ax, CMAP);  clim(ax, [clo chi]);
    if k == 2
        cb = colorbar(ax, 'Units', 'normalized');
        cb.Position = [(x0 + BOXW + 0.55) / WG, y0 / HG, 0.30 / WG, BOXW / HG];
        ax.Position = [x0 / WG, y0 / HG, BOXW / WG, BOXW / HG];
        cb.Limits = [clo chi];  cb.Ticks = ctk;  cb.TickLabels = ctl;  cb.LineWidth = LWBOX;  cb.FontSize = FS;  cb.FontWeight = 'bold';
        cb.Label.Interpreter = 'latex';  cb.Label.String = '$\Vert\mathbf{b}\Vert$ (mT)';  cb.Label.FontSize = FSLAB;
        % [ADDED 2026-12-13 user] title too far: MATLAB places it beyond the widest tick label (the long end labels);
        %   move it left by (widest end label - widest middle label) so it sits next to the middle labels
        drawnow;  tl = cb.TickLabels;  wt = zeros(numel(tl), 1);
        for it = 1:numel(tl)
            ht = text(ax, 0, 0, tl{it}, 'Units', 'inches', 'FontSize', FS, 'FontWeight', 'bold', 'Visible', 'off');
            e = ht.Extent;  wt(it) = e(3);  delete(ht);
        end
        cb.Label.Units = 'inches';  lp = cb.Label.Position;
        cb.Label.Position = [lp(1) - (max(wt([1 end])) - max(wt(2:end-1))), lp(2:end)];
    end
end
fig.PaperUnits = 'inches';  fig.PaperSize = [WG HG];  fig.PaperPosition = [0 0 WG HG];
out = fullfile(OUTDIR, 'fig2-2-6_charge_pos.png');  if ~isempty(getenv('SF_OUT')), out = getenv('SF_OUT'); end
print(fig, out, '-dpng', '-r150');  close(fig);
fprintf('colour bar labels %s\nwrote %s\n', strjoin(ctl, ' '), out);

% =====================================================================================
function Pc = make_Pc_(e17, Pc_base)
    E = zeros(3, 6);
    E(:,1) = e17(1:3);   E(:,2) = e17(4:6);   E(:,3) = e17(7:9);   E(:,4) = e17(10:12);   E(:,5) = e17(13:15);
    E(1,6) = e17(16);    E(2,6) = e17(17);    E(3,6) = e17(1) - e17(4) + e17(8) - e17(11) + e17(15);
    Pc = Pc_base + E;
end

function [px, pz] = pole_outline_(c, p)
% y = 0 section of pole p (P1 / P2 lie in the y = 0 plane); same construction as plot_circuit_side.m.
    th = c.pole_angles(p) * pi/180;
    if c.pole_is_lower(p)
        a = [cos(th); sin(th); 0];  v = [0; 0; -1];  half = true;
    else
        inc = c.upper_incline;  a = [cos(inc)*cos(th); cos(inc)*sin(th); sin(inc)];
        pu = cross(a, [0; 0; 1]);  pu = pu / norm(pu);  v = cross(a, pu);  half = false;
    end
    tip = [c.pole_tip_x(p); c.pole_tip_y(p); c.pole_tip_z_wp(p)] * 1e3;
    rf = c.POLE_TIP_R * 1e3;  beta = atan2(c.POLE_R, c.POLE_CONE_LEN);  L = 3.5;
    ts = rf * (1 + sin(beta));  rt = rf * cos(beta);
    psi = linspace(0, pi/2 + beta, 24);  t = linspace(ts, L, 40);
    axoff = [rf * (1 - cos(psi)), t(2:end)];
    radm  = [rf * sin(psi), rt + (t(2:end) - ts) * tan(beta)];
    edgeP = tip + a .* axoff + v .* radm;
    if half
        poly = [tip + a .* axoff, fliplr(edgeP)];
    else
        poly = [edgeP, fliplr(tip + a .* axoff - v .* radm)];
    end
    px = poly(1, :);  pz = poly(3, :);
end

function axis_line_(ax, d, XL, ZL, col, LW, LWH)
% dashed actuator axis x_a through the origin, clipped to the frame; arrow head at the +x_a end.
%   [MODIFIED 2026-12-09] drawn twice: a wider white solid line underneath (halo), the dark dashed line on top.
    d = d(:) / norm(d);   ts = [XL / d(1), ZL / d(2)];   tin = [];
    for t = ts
        q = t * d;
        if q(1) >= XL(1) - 1e-9 && q(1) <= XL(2) + 1e-9 && q(2) >= ZL(1) - 1e-9 && q(2) <= ZL(2) + 1e-9
            tin(end + 1) = t; %#ok<AGROW>
        end
    end
    if numel(tin) < 2, return; end
    mg = 0.08 * diff(XL);   t0 = min(tin);   t1 = max(tin) - mg / abs(d(1));
    p0 = t0 * d;   p1 = t1 * d;
    hl = 0.05 * diff(XL);   R = @(a) [cos(a) -sin(a); sin(a) cos(a)];   Wg = [R(0.45) * (-d), R(-0.45) * (-d)];
    for pass = 1:2
        if pass == 1, c = 'w'; lw = LWH; ls = '-'; else, c = col; lw = LW; ls = '--'; end
        plot(ax, [p0(1) p1(1)], [p0(2) p1(2)], ls, 'Color', c, 'LineWidth', lw);
        for w = Wg
            plot(ax, [p1(1) p1(1) + w(1) * hl], [p1(2) p1(2) + w(2) * hl], '-', 'Color', c, 'LineWidth', lw);
        end
    end
end

function halo_text_(ax, P, str, fs, col, off, boxw, w)
% text with a white halo: eight white copies offset by OFF points, then the coloured text on top
    mm_per_pt = diff(w.lx) / (boxw * 72);                 % data units per point (square box, equal axes)
    o = off * mm_per_pt;
    args = {'Interpreter', 'tex', 'FontName', 'Times New Roman', 'FontSize', fs, ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle'};
    for a = (0:7) * pi / 4
        text(ax, P(1) + o * cos(a), P(2) + o * sin(a), str, args{:}, 'Color', 'w');
    end
    text(ax, P(1), P(2), str, args{:}, 'Color', col);
end

function p1 = axis_head_(d, XL, ZL)
% +x_a end (arrow head) of the dashed axis inside the frame, same clipping as axis_line_
    d = d(:) / norm(d);   ts = [XL / d(1), ZL / d(2)];   tin = [];
    for t = ts
        q = t * d;
        if q(1) >= XL(1) - 1e-9 && q(1) <= XL(2) + 1e-9 && q(2) >= ZL(1) - 1e-9 && q(2) <= ZL(2) + 1e-9
            tin(end + 1) = t; %#ok<AGROW>
        end
    end
    p1 = (max(tin) - 0.08 * diff(XL) / abs(d(1))) * d;
end

function keep = thin_(u, v, in, r, seed, prio)
% Random-order greedy thinning (as fig2_1_8_b_arrows.m): keep a node only if every kept node is farther than r.
    if nargin < 6, prio = []; end
    rng(seed);  idx = find(in);  idx = idx(randperm(numel(idx)));
    idx = [prio(:); idx(~ismember(idx, prio))];                    % priority nodes first (always kept)
    keep = false(size(u));  cs = r;
    H = containers.Map('KeyType', 'char', 'ValueType', 'any');
    for i = idx(:)'
        cx = floor(u(i) / cs);  cz = floor(v(i) / cs);  ok = true;
        for dx = -1:1
            for dz = -1:1
                key = sprintf('%d_%d', cx + dx, cz + dz);
                if isKey(H, key)
                    L = H(key);
                    if any(hypot(u(L) - u(i), v(L) - v(i)) < r), ok = false; break; end
                end
            end
            if ~ok, break; end
        end
        if ok
            keep(i) = true;  key = sprintf('%d_%d', cx, cz);
            if isKey(H, key), H(key) = [H(key) i]; else, H(key) = i; end
        end
    end
end

function draw_arrows_(ax, A, w, HA, ANG, LW, CMAP, clo, chi)
% Equal-length arrows in box units (direction from (b_x, b_z)), colour bins of ||b||; open heads (fig2_1_8_b_arrows.m).
    sx = diff(w.lx);  sz = diff(w.lz);
    du = A.bx / sx;  dv = A.bz / sz;  n = hypot(du, dv);  du = du ./ n;  dv = dv ./ n;
    L = A.L;
    u0 = (A.x - w.lx(1)) / sx - 0.5 * L .* du;  v0 = (A.z - w.lz(1)) / sz - 0.5 * L .* dv;
    u1 = u0 + L .* du;  v1 = v0 + L .* dv;
    ca = cosd(ANG);  sa = sind(ANG);  h = HA * L;
    hu1 = u1 - h .* (ca * du - sa * dv);  hv1 = v1 - h .* (sa * du + ca * dv);
    hu2 = u1 - h .* (ca * du + sa * dv);  hv2 = v1 - h .* (-sa * du + ca * dv);
    X = @(uu) w.lx(1) + uu * sx;  Z = @(vv) w.lz(1) + vv * sz;
    ci = min(max(round((A.b - clo) / (chi - clo) * (size(CMAP, 1) - 1)) + 1, 1), size(CMAP, 1));
    for c = unique(ci)'
        s = find(ci == c);  N = nan(size(s));
        xs = [X(u0(s)) X(u1(s)) N X(hu1(s)) X(u1(s)) X(hu2(s)) N]';
        zs = [Z(v0(s)) Z(v1(s)) N Z(hv1(s)) Z(v1(s)) Z(hv2(s)) N]';
        plot(ax, xs(:), zs(:), '-', 'Color', CMAP(c, :), 'LineWidth', LW, 'Clipping', 'on');
    end
end

function [lo, hi, tk] = cbar_ticks_(lim)
% figure-style.md rule 14 (as fig2_1_8_b_arrows.m); [ADDED 2026-12-09] if no step in {1,2,2.5,5} x 10^k gives
%   3-5 segments, take the step whose segment count is closest to that band (e.g. 6..1337 -> step 250).
    q = min(1, 10^(floor(log10(lim(2))) - 2));
    lo = floor(lim(1) / q) * q;  hi = ceil(lim(2) / q) * q;
    best = inf;  s = NaN;
    for e = floor(log10(hi - lo)) - 1 : floor(log10(hi - lo)) + 1
        for m = [1 2 2.5 5]
            st = m * 10^e;  n = (hi - lo) / st;  dn = max([3 - n, n - 5, 0]);
            if dn < best, best = dn;  s = st; end
        end
    end
    mid = (ceil(lo / s) * s) : s : hi;  mid = mid(mid - lo >= s / 2 & hi - mid >= s / 2);
    tk = [lo, mid, hi];
end
