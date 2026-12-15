% FIG2_1_8_B_ARROWS  Flux-path arrow plots (side view, y = 0) of the four single-pole models of Sec. 2.1.3,
%   2 x 2 array (a)-(d) as in Fig. 2.4, windows as Fig. 2.5, one shared colour bar (|b|) on the right.
%   Data  : D:\Maxwell_sim\Single_pole\export\<case><SUF>\B_plot.fld ((d) flat z0: L0 _cyl, user 2026-12-03) (Maxwell grid export on y = 0, 0.015 mm,
%           user 2026-12-02; L1 solutions, same as Table 2.1).  Maxwell frame: pole body +x -> display x = -x,
%           b_x(display) = -B_x; z measured from the calibration axis ((d): axis z = -1.5 mm).
%   Arrows: equal length (direction only), colour = |b| (jet, linear, shared limits = min/max of the drawn arrows,
%           figure-style.md rule 14); grid nodes thinned at random with a minimum spacing (same in box units for
%           every panel) so the arrows look naturally scattered, not lattice-aligned (user 2026-12-02); raw FEM values.
%   Output: thesis/figures/ch2/ch2-1/fig2-1-8_b_arrows.png
%   Style : FEM_sim .claude/rules/figure-style.md (FS 60, LWBOX 5, square panels, colour bar rules 14).

clear; clc;
HERE   = fileparts(mfilename('fullpath'));
OUTDIR = fullfile(fileparts(fileparts(fileparts(HERE))), 'figures', 'ch2', 'ch2-1');
EXPD   = 'D:\Maxwell_sim\Single_pole\export';

GRID = {'cylinder_sharp_tip', 'cylinder_half_sharp_tip'; ...
        'Slant_pole_block',   'Flat_pole_block'};          % (d): flat plate, mid-plane axis (user 2026-12-03)
ZAX  = containers.Map(GRID(:)', {0, 0, 0, -1.5});              % calibration-axis z in the Maxwell frame [mm]
SUF  = containers.Map(GRID(:)', {'_cyl_L1', '_cyl_L1', '_cyl_L1', '_cyl'});   % (d) L0 converged (user 2026-12-03: L0 for plate)
% display windows (= Fig. 2.5): [xlim; zlim], x ticks, z ticks
WIN.cone  = struct('lx', [-4.5 0.5], 'lz', [-2.5 2.5],   'tx', [-3 -1.5], 'tz', [-1.25 1.25]);   % 5 mm like (c)(d) (user 2026-12-02)
WIN.slant = struct('lx', [-4.5 0.5], 'lz', [-4 1],       'tx', [-3 -1.5], 'tz', [-3 -2 -1]);
WIN.step  = struct('lx', [-4.5 0.5], 'lz', [-2 2],       'tx', [-3 -1.5], 'tz', [-1 1]);
WK = containers.Map(GRID(:)', {'cone', 'slant', 'cone', 'step'});    % (d) flat plate z = -1.5..1.5 about the axis

% ---- style (figure-style.md) ----
FS = 60;  FSLAB = FS;  LWBOX = 5.0;  LWPOLE = 3.0;  LWA = 1.6;
CPOLE = [0.94 0.95 0.97];  CEDGE = [0.30 0.32 0.38];
RN  = 0.019;              % min arrow spacing far from the tip [fraction of the box side] -> ~2000 arrows per panel
LMODE = 'unit';  LMAX = 3 * RN;   % 'unit' = equal length (direction only); 'length' = length ~ |b| (check only)
LA  = 0.8 * RN;           % arrow length [box fraction] = 0.8 x local spacing
% denser arrows near the tip (user 2026-12-02): fine export B_tip.fld (|x|,|z| <= 0.15 mm, 0.005 mm grid) replaces
% B_plot.fld inside that square; spacing grows linearly from RTIP at the tip to RN at distance DTIP [mm]
RTIP = 0.008;  DTIP = 0.15;  FINE = 0.15;     % [mm]
USE_TIP = false;   % user 2026-12-02: keep the uniform-density version (fine tip grid pushed the colour bar to 356 mT)
HA  = 0.35;  ANG = 25;    % head length (fraction of LA), half angle [deg]
NC  = 256;  CMAP = jet(NC);
CQ  = [1.00 0.40 0.80];  MSQ = 24;   % equivalent-charge marker: pink filled dot (user 2026-12-02)
W = 14.5;  AXPOS = [0.215 0.160 0.700 0.700];  BOXW = AXPOS(3) * W;
% [MODIFIED 2026-12-07 user] thesis-wide panel spacing at \includegraphics width 1.0\textwidth:
%   horizontal blank between columns = 3.3 mm, vertical blank between rows = 5.4 mm on the page.
%   DCW / DCH [in] widen/narrow the column / row cells; values set from gap measurements of the output.
%   [FIX 2026-12-07] DCW now changes ONLY the step between columns (x0 = (c-1)*(CW+DCW)), so the outer
%   right margin is unchanged (shrinking CW itself clipped the right-most tick label).
DCW = -0.1373;  DCH = 0.1421;   % from 2026-12-07 measurement: gaps 3.88 / 4.73 mm -> 3.3 / 5.4 mm
CW = W;  CAPH = 1.3;  CH = 13.3 + CAPH + DCH;  CBW = 4.2;           % colour-bar column width [in]
ZLGAP = 0.021;

% ---- data: thinned arrows per panel ----
S = struct();  allB = [];
P = pole_outlines_();
for k = 1:numel(GRID)
    m = GRID{k};  w = WIN.(WK(m));
    f = fullfile(EXPD, [m SUF(m)], 'B_plot.fld');
    if ~isfile(f), S.(m) = []; fprintf('%-24s no data yet\n', m); continue; end
    D = read_fld_(f);
    ft = fullfile(EXPD, [m SUF(m)], 'B_tip.fld');
    rmm = RN * diff(w.lx) * ones(size(D, 1), 1);                % local spacing [mm]
    if USE_TIP && isfile(ft)                                    % fine tip grid replaces the coarse one near the tip
        Dt = read_fld_(ft);
        out = ~(abs(D(:, 1)) <= FINE & abs(D(:, 3) - ZAX(m)) <= FINE);
        D = [D(out, :); Dt];
        dtip = hypot(D(:, 1), D(:, 3) - ZAX(m));               % distance from the tip (Maxwell frame, tip at x = 0)
        rmm = RTIP + (RN * diff(w.lx) - RTIP) * min(dtip / DTIP, 1);
    end
    x = -D(:, 1);  z = D(:, 3) - ZAX(m);  bx = -D(:, 4) * 1e3;  bz = D(:, 6) * 1e3;
    bm = sqrt(sum((D(:, 4:6) * 1e3).^2, 2));
    in = x >= w.lx(1) & x <= w.lx(2) & z >= w.lz(1) & z <= w.lz(2) & bm > 0;
    u = (x - w.lx(1)) / diff(w.lx);  v = (z - w.lz(1)) / diff(w.lz);
    rb = rmm / diff(w.lx);                                      % local spacing [box units]
    keep = thin_(u, v, in, rb, 7);
    S.(m) = struct('x', x(keep), 'z', z(keep), 'bx', bx(keep), 'bz', bz(keep), 'b', bm(keep), 'L', 0.8 * rb(keep));
    allB = [allB; bm(keep)];                                    %#ok<AGROW>
    fprintf('%-24s %6d grid pts -> %5d arrows, |b| %.3f .. %.1f mT\n', m, size(D, 1), nnz(keep), min(bm(keep)), max(bm(keep)));
end
[clo, chi, ctk] = cbar_ticks_([min(allB) max(allB)]);

% ---- figure ----
[nr, nc] = size(GRID);
WG = nc * CW + (nc - 1) * DCW + CBW;  HG = nr * CH;
fig = figure('Units', 'inches', 'Position', [1 1 WG HG], 'Color', 'w', 'Visible', 'off');
for r = 1:nr
    for c = 1:nc
        m = GRID{r, c};  w = WIN.(WK(m));
        x0 = (c - 1) * (CW + DCW) + AXPOS(1) * W;  y0 = (nr - r) * CH + CAPH + AXPOS(2) * W;
        ax = axes(fig, 'Units', 'normalized', 'Position', [x0 / WG, y0 / HG, BOXW / WG, BOXW / HG]);
        AX(r, c) = ax;                                          %#ok<SAGROW>
        ax.Toolbar.Visible = 'off';  disableDefaultInteractivity(ax);  hold(ax, 'on');
        Pk = P(strcmp({P.name}, m));
        patch(ax, -Pk.x * 1e-3, Pk.z * 1e-3, CPOLE, 'EdgeColor', 'none');
        if ~isempty(S.(m)), draw_arrows_(ax, S.(m), w, LA, HA, ANG, LWA, CMAP, clo, chi, LMODE, LMAX); end
        patch(ax, -Pk.x * 1e-3, Pk.z * 1e-3, 'k', 'FaceColor', 'none', 'EdgeColor', CEDGE, 'LineWidth', LWPOLE);
        lq = lhat_(fullfile(EXPD, [m SUF(m)], 'B.fld'));      % equivalent charge on the axis, l_hat behind the tip (Table 2.1)
        plot(ax, -lq, 0, 'o', 'MarkerSize', MSQ, 'MarkerFaceColor', CQ, 'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
        fprintf('%-24s charge at x = %.5f mm (l_hat %.2f um)\n', m, -lq, lq * 1e3);
        xlim(ax, w.lx);  ylim(ax, w.lz);
        set(ax, 'XTick', w.tx, 'YTick', w.tz(w.tz ~= 0), 'FontSize', FS, 'FontWeight', 'bold', 'LineWidth', LWBOX, ...
            'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.02 0.02]);
        yt = w.lz(1) - 0.064 * diff(w.lz);
        text(ax, w.lx(1), yt, num2str(w.lx(1)), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
        text(ax, w.lx(2), yt, num2str(w.lx(2)), 'HorizontalAlignment', 'center', 'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
        text(ax, w.lx(1) - ZLGAP * diff(w.lx), 0, '0', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle', ...
             'FontSize', FS, 'FontWeight', 'bold', 'Clipping', 'off');
        xlabel(ax, '$x$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
        ylabel(ax, '$z$ (mm)', 'Interpreter', 'latex', 'FontSize', FSLAB);
        if isempty(S.(m))
            text(ax, mean(w.lx), mean(w.lz), 'pending', 'HorizontalAlignment', 'center', 'FontSize', FS, 'Color', [0.6 0 0]);
        end
        zc = w.lz(1) - (AXPOS(2) * W + CAPH * 0.45) / BOXW * diff(w.lz);
        text(ax, mean(w.lx), zc, ['(' char('a' + (r - 1) * nc + c - 1) ')'], 'Interpreter', 'latex', 'FontSize', FSLAB, ...
             'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'Clipping', 'off');
    end
end
% [ADDED 2026-12-07 user] y-axis titles at the same distance from every box: MATLAB places each ylabel left of
%   its own (different-width) tick labels, so move all of them to the left-most automatic position.
drawnow;
YLX = zeros(size(AX));
for k = 1:numel(AX), AX(k).YLabel.Units = 'normalized';  YLX(k) = AX(k).YLabel.Position(1); end
for k = 1:numel(AX), p = AX(k).YLabel.Position;  p(1) = min(YLX(:));  AX(k).YLabel.Position = p; end
fprintf('ylabel x (box units) before: %s -> all %.4f\n', mat2str(YLX(:)', 4), min(YLX(:)));
% shared colour bar, right column, spanning both rows of boxes
axc = axes(fig, 'Units', 'normalized', 'Position', [(nc * CW + (nc - 1) * DCW + 0.2) / WG, (CAPH + AXPOS(2) * W) / HG, 0.01, 0.01], 'Visible', 'off');
colormap(axc, CMAP);  caxis(axc, [clo chi]);
cb = colorbar(axc, 'Units', 'normalized');
cb.Position = [(nc * CW + (nc - 1) * DCW + 0.35) / WG, (CAPH + AXPOS(2) * W) / HG, 0.55 / WG, ((nr - 1) * CH + BOXW) / HG];
cb.Limits = [clo chi];  cb.Ticks = ctk;  cb.LineWidth = LWBOX;  cb.FontSize = FS;  cb.FontWeight = 'bold';
cb.Label.Interpreter = 'latex';  cb.Label.String = '$\Vert\mathbf{b}\Vert$ (mT)';  cb.Label.FontSize = FSLAB;   % norm, as in the text (user 2026-12-02)
fig.PaperUnits = 'inches';  fig.PaperSize = [WG HG];  fig.PaperPosition = [0 0 WG HG];
if strcmp(LMODE, 'length'), out = fullfile(OUTDIR, 'check_b_arrows_length.png'); else, out = fullfile(OUTDIR, 'fig2-1-8_b_arrows.png'); end
print(fig, out, '-dpng', '-r150');
close(fig);
fprintf('colour bar [%g %g], ticks %s\nwrote %s\n', clo, chi, mat2str(ctk), out);

% =====================================================================================
function keep = thin_(u, v, in, r, seed)
% Random-order greedy thinning with a per-node spacing r (box units): keep a node only if every kept node is
% farther than max(r_i, r_j) -> natural scatter, denser where r is small (near the tip).
    rng(seed);  idx = find(in);  idx = idx(randperm(numel(idx)));
    if isscalar(r), r = r * ones(size(u)); end
    keep = false(size(u));  cs = min(r(in));  ns = ceil(max(r(in)) / cs);
    H = containers.Map('KeyType', 'char', 'ValueType', 'any');
    for i = idx(:)'
        cx = floor(u(i) / cs);  cz = floor(v(i) / cs);  ok = true;
        for dx = -ns:ns
            for dz = -ns:ns
                key = sprintf('%d_%d', cx + dx, cz + dz);
                if isKey(H, key)
                    L = H(key);
                    if any(hypot(u(L) - u(i), v(L) - v(i)) < max(r(L), r(i))), ok = false; break; end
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

function draw_arrows_(ax, A, w, LA, HA, ANG, LW, CMAP, clo, chi, LMODE, LMAX)
% Equal-length arrows in box units (direction from (b_x, b_z)), colour bins of |b|; open heads.
    sx = diff(w.lx);  sz = diff(w.lz);
    du = A.bx / sx;  dv = A.bz / sz;  n = hypot(du, dv);  du = du ./ n;  dv = dv ./ n;   % unit direction, box units
    if strcmp(LMODE, 'length'), L = LMAX * A.b / chi; else, L = A.L; end   % per-arrow length (0.8 x local spacing)
    u0 = (A.x - w.lx(1)) / sx - 0.5 * L .* du;  v0 = (A.z - w.lz(1)) / sz - 0.5 * L .* dv;   % arrow centred on node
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
% figure-style.md rule 14: ends = data min/max rounded outward at precision q, inner ticks at multiples of s.
    q = min(1, 10^(floor(log10(lim(2))) - 2));
    lo = floor(lim(1) / q) * q;  hi = ceil(lim(2) / q) * q;
    for e = floor(log10(hi - lo)) - 1 : floor(log10(hi - lo)) + 1
        for m = [1 2 2.5 5]
            s = m * 10^e;
            if (hi - lo) / s >= 3 && (hi - lo) / s <= 5, break; end
        end
        if (hi - lo) / s >= 3 && (hi - lo) / s <= 5, break; end
    end
    mid = (ceil(lo / s) * s) : s : hi;  mid = mid(mid - lo >= s / 2 & hi - mid >= s / 2);
    tk = [lo, mid, hi];
end

function P = pole_outlines_()
% y = 0 sections (true dimensions, um), model frame: x into the pole, z from the calibration axis (same as Fig. 2.5).
    A = 0.032686;  B = 0.203302;  RT = 0.04;  XE = 10;  T = 1.5;  LS = 3.0;
    n = hypot(1, B);  f = (A + B * RT) / n;  xt = RT - f * B / n;  rt = f / n;
    th = linspace(pi, atan2(rt, xt - RT), 60);
    xu = [RT + RT * cos(th), XE];  zu = [RT * sin(th), A + B * XE];
    P(1) = mk_('cylinder_sharp_tip',      [xu, fliplr(xu)],  [zu, -fliplr(zu)]);
    P(2) = mk_('cylinder_half_sharp_tip', [xu, XE, 0],       [-zu, 0, 0]);
    P(3) = mk_('Slant_pole_block',        [0 XE XE 2*T],     [0 0 -2*T -2*T]);
    P(4) = mk_('Flat_pole_block',         [0 XE XE 0],       [-T -T T T]);       % flat plate, axis on the mid-plane
end

function p = mk_(name, x, z)
    p = struct('name', name, 'x', 1e3 * x, 'z', 1e3 * z);
end

function l = lhat_(f)
% l_hat [mm] of the single-charge fit (Eqs. 2.16-2.18): 50 axis points 0.01-0.5 mm, origin at the tip.
    D = read_fld_(f);  x = abs(D(1:50, 1));  b = abs(D(1:50, 4));
    wf = @(l) 1 ./ (1 + x / l).^2;
    J = @(lg) sum(b.^2) - sum(b .* wf(10^lg))^2 / sum(wf(10^lg).^2);
    l = 10^fminbnd(J, -3, 1, optimset('TolX', 1e-10));
end

function D = read_fld_(f)
% Maxwell .fld: two header lines, then x y z [mm]  Bx By Bz [T].
    fid = fopen(f, 'r');  assert(fid > 0, 'cannot open %s', f);
    fgetl(fid); fgetl(fid);
    C = textscan(fid, '%f %f %f %f %f %f', 'CollectOutput', true);
    fclose(fid);  D = C{1};
end







