%% fig2_1_3_pole_fem.m -- 圖 2.3(a)：單一圓柱錐狀磁極（z = 0 截面）之 FEM 磁場方向箭頭 + 以磁極尖端為圓心、半徑 r 之虛線圓
%  資料：FEM_sim/.../Flux/Maxwell/utils/data/long2016_hexapole_halfcut/arrow_cst.mat（由 FEM_sim utils/scripts 產生）
%  版面與箭頭完全沿用 FEM_sim/.../Flux/Maxwell/plot/long2016_hexapole_halfcut/current/arrow_cst.m（ARROW_MODE = 'unit'，等長 33 um）；
%  本腳本另加：以尖端頂點為圓心、半徑 RC 之黑色虛線圓，及由圓心指向圓周之半徑箭頭並標示 r（使用者指定 2026-12-15；
%  與圖 2.3(b) fig2_1_3_charge_point.m 之圓相同半徑與畫法）。圓、半徑線與 r 標籤處照常畫箭頭（不留白，使用者指定 2026-12-15）。
%  輸出：thesis/figures/ch3/ch3-1/fig2-1-3_pole_fem.{pdf,png}
clc;  clearvars;  close all;
FS = 60;  LWBOX = 5.0;  LWA = 1.6;  W = 14.5;  LUNIT = 33;
LIM = [-1000 1000];  TK = [-500 0 500];
RC = 250;  ANG = 225;  LWC = 4.0;  FSR = 70;      % 圓半徑 [um]、半徑箭頭方向 [deg]、線寬、r 字級（同 q_e）

here = fileparts(mfilename('fullpath'));                              % thesis/plot_scripts/Matlab/ch2-1
S = load('G:\my_workspace\FEM_sim\magnetic_sim\ANSYS\main\matlab\Flux\Maxwell\utils\data\long2016_hexapole_halfcut\arrow_cst.mat');
OUTD = fullfile(fileparts(fileparts(fileparts(here))), 'figures', 'ch3', 'ch3-1');
OUT  = fullfile(OUTD, 'fig2-1-3_pole_fem');

% 圓心 = 磁極尖端頂點（輪廓最左點，y 取 0）
pc = [min(S.x_o) 0];

% 等長箭頭
Uq = S.Uq;  Vq = S.Vq;  n = hypot(Uq, Vq);  n(n == 0) = 1;
Uq = LUNIT * Uq ./ n;  Vq = LUNIT * Vq ./ n;
Xs = S.Xs;  Ys = S.Ys;
[keep, LP] = circle_clear(Xs, Ys, pc, RC, ANG);
Xs = Xs(keep);  Ys = Ys(keep);  Uq = Uq(keep);  Vq = Vq(keep);

fig = figure('Units','inches', 'Position',[0.5 0.5 W W], 'Color','w', 'Visible','off');
ax  = axes(fig, 'Position',[0.11 0.11 0.84 0.84]);
try, ax.Toolbar = []; end                                            %#ok<TRYNC>
try, ax.Interactions = []; end                                       %#ok<TRYNC>
hold(ax, 'on');
patch(ax, S.x_o, S.y_o, [0.82 0.84 0.88], 'FaceAlpha',0.30, 'EdgeColor',[0.28 0.30 0.36], 'LineWidth',4.0);
quiver(ax, Xs, Ys, Uq, Vq, 0, 'Color',[0 0.32 0.70], 'LineWidth',LWA, 'MaxHeadSize',0.35);
draw_circle_r(ax, pc, RC, ANG, LWC, LP, FSR);
axis(ax, 'equal');  xlim(ax, LIM);  ylim(ax, LIM);
set(ax, 'XTick',TK, 'YTick',TK, 'XTickLabel',{}, 'YTickLabel',{}, 'TickDir','in', 'TickLength',[.018 .018], ...
        'LineWidth',LWBOX, 'Box','on', 'Layer','top');
xlabel(ax, '{\itx}-axis', 'Interpreter','tex', 'FontName','Times New Roman', 'FontSize',FS);
ylabel(ax, '{\ity}-axis', 'Interpreter','tex', 'FontName','Times New Roman', 'FontSize',FS);

set(fig, 'PaperUnits','inches', 'PaperSize',[W W], 'PaperPosition',[0 0 W W]);
print(fig, [OUT '.png'], '-dpng', '-r150');
exportgraphics(fig, [OUT '.pdf'], 'ContentType','vector');
close(fig);
fprintf('saved %s  (tip at x = %.1f um, r = %d um)\n', OUT, pc(1), RC);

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
