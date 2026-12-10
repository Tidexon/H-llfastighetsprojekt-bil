% =====================================================================
%  BAKAXEL - HUVUDPROGRAM
%  SE1010 Hållfasthetslära gk med projekt, projekt 215
%
%  Ändra indata i bakaxel_parametrar.m och kör den här filen.
%  Programmet:
%    1. räknar de yttre krafterna (kapitel 2)
%    2. räknar snittstorheterna längs axeln (punkt I)
%    3. dimensionerar D mot plasticering och utmattning (punkt II-V)
%    4. skriver ut resultaten och ritar snittstorheter och spänningar
%
%  Alla filerna måste ligga i samma mapp.
%  Enheter: N, Nm, MPa, m (diametrar skrivs ut i mm).
% =====================================================================

clear; clc; close all;

bakaxel_parametrar         % indata
bakaxel_yttre_krafter      % del 1: yttre krafter
bakaxel_snittstorheter     % del 2: snittstorheter
bakaxel_dimensionering     % del 3-4: iterera fram D

% Spänningar för diametern som ska redovisas
if isempty(D_graf)
    D = D_vald;
else
    D = D_graf;
end
bakaxel_spanningar

%% ======================= UTSKRIFT: YTTRE KRAFTER =======================
fprintf('================ KAPITEL 2: YTTRE KRAFTER ================\n\n');

fprintf('----- Lastfall a: acceleration -----\n');
fprintf('Luftmotstånd F_L = %.1f N, drivkraft F_D = %.1f N\n', FL_a, FD_a);
fprintf('Normalkraft bak N_b = %.1f N, fram N_f = %.1f N\n', Nb_a, Nf_a);
fprintf('Per bakhjul: %.1f N uppåt, %.1f N framåt, moment %.1f Nm\n', Nb_a/2, FD_a/2, FD_a/2*dh/2);
fprintf('Per lager:   %.1f N nedåt, %.1f N bakåt, axiellt 0 N\n', R_vert_a, R_hor_a);
fprintf('Motorns vridmoment M_v = %.1f Nm\n', Mv_a);
if Nf_a < 0, fprintf('VARNING: framhjulen lyfter (N_f < 0)\n'); end

fprintf('\n----- Lastfall b: inbromsning -----\n');
fprintf('Luftmotstånd F_L = %.1f N, bromskraft F_B = %.1f N\n', FL_b, FB_b);
fprintf('Normalkraft bak N_b = %.1f N, fram N_f = %.1f N\n', Nb_b, Nf_b);
fprintf('Per bakhjul: %.1f N uppåt, %.1f N bakåt, moment %.1f Nm\n', Nb_b/2, FB_b/2, FB_b/2*dh/2);
fprintf('Per skiva:   F_b = %.1f N bakåt, T_b = %.1f Nm\n', Fb, Tb);
fprintf('Per lager:   %.1f N nedåt, %.1f N framåt, axiellt 0 N\n', R_vert_b, R_hor_b);
fprintf('Motorns vridmoment M_v = 0 Nm (frikopplad)\n');
if Nb_b <= 0
    fprintf('VARNING: bakhjulen lyfter (N_b <= 0), lastfallet är inte fysikaliskt\n');
else
    fprintf('Erforderlig friktionskoefficient mu = F_B/N_b = %.1f\n', FB_b/Nb_b);
end

fprintf('\n----- Lastfall c: kurvtagning -----\n');
fprintf('gamma_krit = %.3f, gamma = %.3f, fart i kurvan = %.1f km/h\n', gamma_krit, gamma, vc*3.6);
fprintf('Luftmotstånd F_L = F_D = %.1f N, centrifugalkraft F_c = %.1f N\n', FL_c, Fc);
fprintf('Innerhjul: V_bi = %.1f N uppåt, H_bi = %.1f N mot kurvans centrum\n', Vbi, Hbi);
fprintf('Ytterhjul: V_by = %.1f N uppåt, H_by = %.1f N mot kurvans centrum\n', Vby, Hby);
fprintf('Lager A:   R_Ay = %.1f N, R_Ax = %.1f N (axiellt), %.1f N bakåt\n', R_Ay, R_Ax, R_z_c);
fprintf('Lager B:   R_By = %.1f N, axiellt 0 N, %.1f N bakåt\n', R_By, R_z_c);
fprintf('Motorns vridmoment M_v = %.1f Nm\n', Mv_c);
fprintf('(Negativ vertikal lagerkraft = lagret trycker axeln nedåt)\n\n');

% Motorns vridmoment för att accelerera med a1 vid farten v. Lika stort
% reaktionsmoment överförs från motorn till chassit.
fprintf('----- Motorns vridmoment vid accelerationen a1 -----\n');
for v_tab = [0, 50, v_kmh]
    Mv_tab = (m*a1 + 0.5*rho*c*A*(v_tab/3.6)^2)*dh/2;
    fprintf('v = %5.1f km/h:  M_v = %.1f Nm (lika stort moment på chassit)\n', v_tab, Mv_tab);
end
fprintf('\n');

%% ======================= UTSKRIFT: SPÄNNINGAR OCH DIMENSIONERING =======================
fprintf('================ KAPITEL 3: SPÄNNINGAR OCH DIMENSIONERING ================\n\n');
fprintf('Redovisad diameter: D = %.1f mm, d = %.1f mm, kälradie = %.1f mm\n', D*1000, d*1000, rho1*1000);
fprintf('Ansats: D/d = %.3f, rho1/d = %.3f\n', D/d, rho1/d);
fprintf('Kt drag = %.2f, Kt böj = %.2f, Kt vrid = %.2f, q = %.2f, Kf = %.2f\n', ...
        Kt_drag, Kt_boj, Kt_vrid, q, Kf);
fprintf('Tillåten effektivspänning sigma_s/ns = %.0f MPa\n', sigma_s/ns);
fprintf('Tillåten nominell böjspänning i ansatsen vid utmattning = %.0f MPa\n\n', ...
        lambda*delta*sigma_u/(Kf*nu));

for k = 1:3
    fprintf('----- Lastfall %s -----\n', namn{k});
    for j = 1:2
        ii = ians(j);
        fprintf('Ansats x = %.3f m: N = %.1f N, Mx = %.1f Nm, Mb = %.1f Nm\n', ...
                x(ii), N_all(k,ii), Mx_all(k,ii), Mb_all(k,ii));
        fprintf('   med Kt: sigma = %.1f MPa, tau = %.1f MPa, sigma_e = %.1f MPa\n', ...
                sig_ans(k,j), tau_ans(k,j), sige_ans(k,j));
        fprintf('   utmattning: sigma_a = %.1f MPa (nominell)\n', sa_ans(k,j));
    end
    [sige_max, imax] = max(sig_e(k,:));
    fprintf('Högsta nominella effektivspänning: %.1f MPa vid x = %.3f m\n', sige_max, x(imax));
    fprintf('Säkerhet: n_s = %.2f (krav %.1f), n_u = %.2f (krav %.1f)\n', n_s(k), ns, n_u(k), nu);
    fprintf('Krav: D >= %.1f mm (plasticering), D >= %.1f mm (utmattning)\n\n', ...
            D_plast(k)*1000, D_utm(k)*1000);
end

fprintf('==========================================================\n');
fprintf('Dimensionerande lastfall: %s\n', namn{k_krit});
if D_utm(k_krit) >= D_plast(k_krit)
    fprintf('Dimensionerande krav: utmattning\n');
else
    fprintf('Dimensionerande krav: plastisk deformation\n');
end
fprintf('Erforderlig diameter: D = %.1f mm  ->  vald D = %.0f mm, d = %.1f mm\n', ...
        D_krav*1000, D_vald*1000, kvot*D_vald*1000);
fprintf('==========================================================\n');

%% ======================= GRAFER =======================
% Större typsnitt i alla figurer, så att de går att läsa när de skalas ned
% i rapporten. Titlar och axeltexter blir automatiskt lite större än siffrorna.
set(groot, 'defaultAxesFontSize', 13);

xmm = x*1000;
Ty_all = [Ty_a; Ty_b; Ty_c];   Tz_all = [Tz_a; Tz_b; Tz_c];
My_all = [My_a; My_b; My_c];   Mz_all = [Mz_a; Mz_b; Mz_c];

% Snittstorheter, en figur per lastfall. Figuren görs stor så att de sex
% delgraferna får plats med det större typsnittet.
xmark = [0 b1 L/2 L-b1 L]*1000;
for k = 1:3
    figure('Name', ['Snittstorheter, lastfall ' namn{k}], 'Position', [100 100 950 850]);
    storheter = {N_all(k,:), Mx_all(k,:), Ty_all(k,:), Tz_all(k,:), My_all(k,:), Mz_all(k,:)};
    etiketter = {'N [N]', 'M_x [Nm]', 'T_y [N]', 'T_z [N]', 'M_y [Nm]', 'M_z [Nm]'};
    for j = 1:6
        subplot(3,2,j); plot(xmm, storheter{j}, 'LineWidth', 1.5); grid on;
        xlim([0 L*1000]); ylabel(etiketter{j});
        if j >= 5, xlabel('x [mm]'); end
    end
    sgtitle(['Lastfall ' namn{k}]);
end

% Nominell effektivspänning (von Mises) längs axeln, alla tre lastfallen i
% samma graf. Figuren görs bred så att förklaringen inte täcker topparna.
figure('Name', 'Nominella spänningar', 'Position', [100 100 950 550]);
plot(xmm, sig_e(1,:), xmm, sig_e(2,:), xmm, sig_e(3,:), 'LineWidth', 1.5);
hold on;
ymax = 1.15*max(sig_e(:));
grid on; xlim([0 L*1000]); ylim([0 ymax]); xticks(xmark);
xlabel('x [mm]'); ylabel('\sigma_e [MPa]');
title(sprintf('Nominell effektivspänning, D = %.0f mm, d = %.1f mm', D*1000, d*1000));
lgd = legend('Lastfall a (acceleration)', 'Lastfall b (inbromsning)', ...
       'Lastfall c (kurvtagning)', 'Location', 'north');
set(lgd, 'FontSize', 14);

% Motorns vridmoment som funktion av farten (accelerationen a1)
v_plot  = linspace(0, v_kmh, 100);                          % [km/h]
Mv_plot = (m*a1 + 0.5*rho*c*A*(v_plot/3.6).^2)*dh/2;        % [Nm]
figure('Name', 'Motorns vridmoment', 'Position', [100 100 800 500]);
plot(v_plot, Mv_plot, 'LineWidth', 1.5); grid on;
xlabel('Fart v [km/h]'); ylabel('M_v [Nm]');
title(sprintf('Vridmoment för accelerationen a_1 = %.0f m/s^2', a1));

% Resulterande böjmoment för alla tre lastfallen i samma graf
figure('Name', 'Resulterande böjmoment', 'Position', [100 100 950 550]);
plot(xmm, Mb_a, xmm, Mb_b, xmm, Mb_c, 'LineWidth', 1.5); grid on;
xlim([0 L*1000]); xticks(xmark);
ylim([0 1.4*max([Mb_a Mb_b Mb_c])]);   % plats för förklaringen ovanför kurvorna
xlabel('x [mm]'); ylabel('M_b [Nm]');
lgd = legend('Lastfall a (acceleration)', 'Lastfall b (inbromsning)', 'Lastfall c (kurvtagning)', ...
       'Location', 'north');
set(lgd, 'FontSize', 14);

% Säkerhet mot utmattning som funktion av diametern D. Spänningarna räknas
% om för varje D (med sitt eget Kt), och n_u jämförs med kravet. Där en kurva
% skär kravlinjen ligger lastfallets erforderliga diameter.
D_redovisad = D;
D_plot  = (30:0.25:70)/1000;
nu_plot = zeros(3, numel(D_plot));
for i = 1:numel(D_plot)
    D = D_plot(i);
    bakaxel_spanningar
    nu_plot(:,i) = n_u(:);
end
D = D_redovisad;  bakaxel_spanningar          % återställ redovisad diameter

figure('Name', 'Säkerhet mot utmattning', 'Position', [100 100 950 550]);
plot(D_plot*1000, nu_plot, 'LineWidth', 1.5); hold on;
plot([D_plot(1) D_plot(end)]*1000, [nu nu], 'k--', 'LineWidth', 2);
plot([D_vald D_vald]*1000, [0 6], 'k:', 'LineWidth', 1.2);
text(D_plot(1)*1000 + 1, nu + 0.2, ['krav n_u = ' strrep(sprintf('%.1f', nu), '.', ',')], 'FontSize', 13);
text(D_vald*1000 + 0.5, 5.6, sprintf('vald D = %.0f mm', D_vald*1000), 'FontSize', 13);
grid on; xlim([D_plot(1) D_plot(end)]*1000); ylim([0 6]);
xlabel('D [mm]'); ylabel('Säkerhet mot utmattning n');
lgd = legend('Lastfall a (acceleration)', 'Lastfall b (inbromsning)', ...
       'Lastfall c (kurvtagning)', 'Location', 'northwest');
set(lgd, 'FontSize', 14);

% Samma utmattningsvillkor uttryckt i spänning: den effektiva amplituden
% K_f*sigma_a (i sämsta snitt) jämförs med den tillåtna amplituden
% sigma_u/(K_d*K_r*n_u), som inte beror på D och därför blir en vågrät linje.
sa_eff  = lambda*delta*sigma_u ./ nu_plot;     % effektiv amplitud [MPa]
sa_till = lambda*delta*sigma_u / nu;           % tillåten amplitud [MPa]

figure('Name', 'Spänningsamplitud vid utmattning', 'Position', [100 100 950 550]);
plot(D_plot*1000, sa_eff, 'LineWidth', 1.5); hold on;
plot([D_plot(1) D_plot(end)]*1000, [sa_till sa_till], 'k--', 'LineWidth', 2);
plot([D_vald D_vald]*1000, [0 400], 'k:', 'LineWidth', 1.2);
text(D_plot(end)*1000 - 14, sa_till + 15, sprintf('tillåten amplitud %.0f MPa', sa_till), 'FontSize', 13);
text(D_vald*1000 + 0.5, 370, sprintf('vald D = %.0f mm', D_vald*1000), 'FontSize', 13);
grid on; xlim([D_plot(1) D_plot(end)]*1000); ylim([0 400]);
xlabel('D [mm]'); ylabel('Effektiv spänningsamplitud K_f \sigma_a [MPa]');
lgd = legend('Lastfall a (acceleration)', 'Lastfall b (inbromsning)', ...
       'Lastfall c (kurvtagning)', 'Location', 'northeast');
set(lgd, 'FontSize', 14);

% Ljust tema på alla figurer, så att de blir tydliga när de sparas till
% rapporten även om MATLAB är inställt på mörkt tema (funktionen theme
% finns från R2025a; i äldre versioner är figurerna redan ljusa).
if exist('theme', 'file') || exist('theme', 'builtin')
    figurer = findobj('Type', 'figure');
    for f = figurer'
        theme(f, 'light');
    end
end
