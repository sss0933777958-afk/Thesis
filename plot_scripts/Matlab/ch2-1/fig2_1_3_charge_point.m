%% fig2_1_3_charge_point.m -- 點(磁)荷之場箭頭分布（§2.1，與單極 FEM 磁通箭頭圖並排類比）
%  解析式（式 (2.3)）：E_e(p) = k_e q_e r/||r||^3，r = p - p_c；取 q_e = 1、k_e = 1，點荷置於原點，取 z = 0 截面。
%  （點磁荷之 b = (mu_o/4pi) q r/||r||^3 與上式僅差一常數倍，箭頭方向與相對長度完全相同。）
%  箭頭：方向 theta = atan2(E_y, E_x)（不用 atan(E_y/E_x)：其無法分辨相反象限）；長度依 LMODE：
%    'linear' : 長度正比於 ||(E_x, E_y)||（1/r^2 範圍過大，遠處箭頭縮成點）
%    'pow'    : 長度 = LEN*(||E||/max)^PEXP，與參考圖 arrow_cst 相同之壓縮（PEXP = 0.25）
%    'unit'   : 等長箭頭（長度 = LUNIT），僅表示方向
%  範圍：x, y in [-1000, 1000] um（= [-1, 1] mm，與參考圖相同）。定案採 LMODE = 'unit'（等長箭頭）。
%  原點畫一圓點並標示點電荷 q_e（圖 2.3(b) 為點電荷之電場，作為類比對象）；箭頭藍色。比例尺（每 um 之英吋數）與參考圖相同，故兩圖並排時箭頭與字級一致。
%  版面依 FEM_sim/.../Flux/Maxwell/plot/long2016_hexapole_halfcut/current/arrow_cst.m。
%  另加：以點電荷為圓心、半徑 RC 之黑色虛線圓及半徑箭頭標示 r（使用者指定 2026-12-15；與圖 2.3(a) fig2_1_3_pole_fem.m 相同半徑與畫法）。
%  輸出：thesis/figures/ch3/ch3-1/fig2-1-3_charge_point<OUTSUFFIX>.{pdf,png}（圖 2.3(b)；2026-12-11 figures 夾重整後之路徑）
clc;  clearvars -except LMODE OUTSUFFIX;  close all;

%% 參數
qe = 1;  ke = 1;                     % 點荷電荷量、常數（正規化）
pc = [0 0];                          % 點荷位置
XLIM = [-1000 1000];  YLIM = [-1000 1000];     % [um]
NARR = 2000;  JIT = 0.9;  LEN = 33;  % 箭頭數、抖動比例、最長箭頭（同參考圖）
if ~exist('LMODE','var'), LMODE = 'unit'; end
PEXP = 0.25;                         % 'pow' 模式之壓縮指數（同參考圖）
LUNIT = 33;                          % 'unit' 模式箭頭長度 [um]（= LEN）；FEM 對照圖 arrow_cst 亦改為等長 33 um
RDOT = 22;                           % 圓點半徑 [um]；其內不畫箭頭
FS = 60;  LWBOX = 5.0;  LWA = 1.6;  W = 14.5;
XTK = [-500 0 500];  YTK = [-500 0 500];
RC = 250;  ANG = 225;  LWC = 4.0;  FSR = 70;   % 圓半徑 [um]、半徑箭頭方向 [deg]、線寬、r 字級（同圖 2.3(a)）

% 版面：參考圖 axes 寬 0.84*W 對應 2000 um；此處 x 只有 1000 um → axes 寬減半，figure 寬隨之縮小
s_in = 0.84*W / 2000;                          % [in/um]
axW = s_in * diff(XLIM);  axH = s_in * diff(YLIM);
mL = 0.11*W;  mB = 0.11*W;  mR = 0.05*W;  mT = 0.05*W;
FW = mL + axW + mR;  FH = mB + axH + mT;

here = fileparts(mfilename('fullpath'));
OUTD = fullfile(fileparts(fileparts(fileparts(here))), 'figures', 'ch3', 'ch3-1');   % here = thesis/plot_scripts/Matlab/ch2-1
if ~exist(OUTD, 'dir'), mkdir(OUTD); end
if ~exist('OUTSUFFIX','var'), OUTSUFFIX = ''; end
OUT  = fullfile(OUTD, ['fig2-1-3_charge_point' OUTSUFFIX]);

%% 抖動格點上的箭頭位置（同參考圖之建構方式）
h  = sqrt(diff(XLIM)*diff(YLIM) / NARR);
nx = round(diff(XLIM)/h);  ny = round(diff(YLIM)/h);
hx = diff(XLIM)/nx;  hy = diff(YLIM)/ny;
[gx, gy] = meshgrid(0:nx-1, 0:ny-1);  rng(0);
Xs = XLIM(1) + (gx(:) + 0.5 + JIT*(rand(numel(gx),1) - 0.5)) * hx;
Ys = YLIM(1) + (gy(:) + 0.5 + JIT*(rand(numel(gy),1) - 0.5)) * hy;

%% 解析場（式 (2.3)）
rx = Xs - pc(1);  ry = Ys - pc(2);
rn = hypot(rx, ry);
LBL  = [-185 185];  FSQ = 85;           % q_e 標籤位置（相對圓點）[um] 與字級（加大，縮至半欄寬仍清楚）
keep = rn > 1.5*RDOT & ~(Xs > pc(1)+LBL(1)-180 & Xs < pc(1)+LBL(1)+15 & Ys > pc(2)+LBL(2)-15 & Ys < pc(2)+LBL(2)+190);  % 圓點與 q_e 標籤處不畫
[kc, LP] = circle_clear(Xs, Ys, pc, RC, ANG);  keep = keep & kc;          % 圓、半徑線與 r 標籤處不畫
Xs = Xs(keep);  Ys = Ys(keep);  rx = rx(keep);  ry = ry(keep);  rn = rn(keep);
Ex = ke * qe * rx ./ rn.^3;
Ey = ke * qe * ry ./ rn.^3;

%% 箭頭方向與長度
th  = atan2(Ey, Ex);                 % 場之方向
Em  = hypot(Ex, Ey);                 % 場之大小
switch LMODE
    case 'linear', L = LEN * Em ./ max(Em);             % 長度正比於 ||E||
    case 'pow',    L = LEN * (Em ./ max(Em)).^PEXP;     % 壓縮（同參考圖）
    case 'unit',   L = LUNIT * ones(size(Em));          % 等長，僅表示方向
end
Uq  = L .* cos(th);  Vq = L .* sin(th);

%% 繪圖
fig = figure('Units','inches', 'Position',[0.5 0.5 FW FH], 'Color','w', 'Visible','off');
ax  = axes(fig, 'Units','inches', 'Position',[mL mB axW axH]);
try, ax.Toolbar = []; end                                            %#ok<TRYNC>
try, ax.Interactions = []; end                                       %#ok<TRYNC>
hold(ax, 'on');
quiver(ax, Xs, Ys, Uq, Vq, 0, 'Color',[0 0.32 0.70], 'LineWidth',LWA, 'MaxHeadSize',0.35);
draw_circle_r(ax, pc, RC, ANG, LWC, LP, FSR);
% 原點之磁荷：完整圓點（不被軸框裁切）+ 標示 q
tt = linspace(0, 2*pi, 100);
patch(ax, pc(1) + RDOT*cos(tt), pc(2) + RDOT*sin(tt), [0.85 0.15 0.15], 'EdgeColor','k', 'LineWidth',2, 'Clipping','off');
text(ax, pc(1) + LBL(1), pc(2) + LBL(2), '{\itq}_{\ite}', 'Interpreter','tex', 'FontName','Times New Roman', 'FontSize',FSQ, ...   % Times（使用者指定 2026-12-03）
     'HorizontalAlignment','right', 'VerticalAlignment','bottom');
axis(ax, 'equal');  xlim(ax, XLIM);  ylim(ax, YLIM);
set(ax, 'XTick',XTK, 'YTick',YTK, 'XTickLabel',{}, 'YTickLabel',{}, 'TickDir','in', 'TickLength',[.018 .018], ...
        'LineWidth',LWBOX, 'Box','on', 'Layer','top');
xlabel(ax, '{\itx}-axis', 'Interpreter','tex', 'FontName','Times New Roman', 'FontSize',FS);
ylabel(ax, '{\ity}-axis', 'Interpreter','tex', 'FontName','Times New Roman', 'FontSize',FS);

set(fig, 'PaperUnits','inches', 'PaperSize',[FW FH], 'PaperPosition',[0 0 FW FH]);
print(fig, [OUT '.png'], '-dpng', '-r150');
exportgraphics(fig, [OUT '.pdf'], 'ContentType','vector');
close(fig);
fprintf('saved %s  [%s]  (arrows %d, max/min |E| = %.3g)\n', OUT, LMODE, numel(Xs), max(Em)/min(Em));

%% ---- 共用：圓／半徑線／r 標籤附近之箭頭剔除，與繪製（與 fig2_1_3_charge_point.m 相同） ----
function [keep, LP] = circle_clear(X, Y, pc, RC, ANG)
    d   = [cosd(ANG) sind(ANG)];                  % 半徑方向
    nrm = [-d(2) d(1)];                           % 法向（標籤偏移方向）
    LP  = pc + 0.5*RC*d - 60*nrm;                 % r 標籤位置
    rx = X - pc(1);  ry = Y - pc(2);  rr = hypot(rx, ry);
    t  = rx*d(1) + ry*d(2);  s = rx*nrm(1) + ry*nrm(2);
    onCirc = abs(rr - RC) < 25;                                  % 圓周
    onRad  = t > 0 & t < RC + 10 & abs(s) < 25;                  % 半徑線
    onLab  = abs(X - LP(1)) < 60 & abs(Y - LP(2)) < 75;          % r 標籤
    keep = true(size(X));                        % 使用者指定 2026-12-15：圓與 r 周圍不留白，不剔除箭頭
    keep = keep | onCirc | onRad | onLab;        %#ok<NASGU> 保留判斷式供日後切換
end

function draw_circle_r(ax, pc, RC, ANG, LWC, LP, FSR)
    tt = linspace(0, 2*pi, 400);
    plot(ax, pc(1) + RC*cos(tt), pc(2) + RC*sin(tt), '--', 'Color','k', 'LineWidth',LWC);
    d = [cosd(ANG) sind(ANG)];  nrm = [-d(2) d(1)];
    HL = 50;  HW = 18;                                           % 箭頭頭長、半寬 [um]
    tip = pc + RC*d;  base = tip - HL*d;
    plot(ax, [pc(1) base(1)], [pc(2) base(2)], '-', 'Color','k', 'LineWidth',LWC);
    patch(ax, [tip(1) base(1)+HW*nrm(1) base(1)-HW*nrm(1)], [tip(2) base(2)+HW*nrm(2) base(2)-HW*nrm(2)], 'k', 'EdgeColor','none');
    text(ax, LP(1), LP(2), '{\itr}', 'Interpreter','tex', 'FontName','Times New Roman', 'FontSize',FSR, ...
         'HorizontalAlignment','center', 'VerticalAlignment','middle');
end
