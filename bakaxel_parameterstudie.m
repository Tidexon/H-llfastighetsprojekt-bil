% =====================================================================
%  BAKAXEL - PARAMETERSTUDIE
%  SE1010 Hållfasthetslära gk med projekt, projekt 215
%
%  Räknar erforderlig axeldiameter D när en parameter i taget ändras.
%  Övriga parametrar har värdena i bakaxel_parametrar.m.
%  Lägg till eller ta bort rader i tabellen "studie" nedan. Namnet måste
%  vara exakt samma som variabelns namn i bakaxel_parametrar.m.
%
%  Punkter där lastfallen inte är fysikaliska (bakhjulen lyfter vid
%  inbromsning eller framhjulen lyfter vid acceleration) hoppas över.
% =====================================================================

clear; clc; close all;

% Intervallen är typiska värden för den här typen av fordon.
%        parameter   värden                  axeltext
studie = {'v_kmh',   70:5:120,               'Maxfart v [km/h]';
          'm',       100:10:200,             'Massa m [kg]';
          'h',       0.30:0.02:0.60,         'Tyngdpunktens höjd h [m]';
          'b1',      0.10:0.01:0.20,         'Avstånd hjul - lager b_1 [m]';
          'dh',      0.24:0.02:0.40,         'Hjuldiameter d_h [m]';
          'rho1',    0.001:0.0005:0.004,     'Kälradie \rho_1 [m]'};

antal = size(studie, 1);
figure('Name', 'Parameterstudie');

for ip = 1:antal
    p_namn  = studie{ip,1};
    p_varde = studie{ip,2};
    D_res   = NaN(size(p_varde));      % erforderlig D
    Dp_res  = NaN(size(p_varde));      % krav plasticering (största lastfall)
    Du_res  = NaN(size(p_varde));      % krav utmattning (största lastfall)
    k_res   = NaN(size(p_varde));      % dimensionerande lastfall

    for jv = 1:numel(p_varde)
        bakaxel_parametrar                         % grundvärden
        eval([p_namn ' = p_varde(jv);']);          % ändra en parameter
        bakaxel_yttre_krafter
        if Nb_b <= 0 || Nf_a < 0
            continue                               % ej fysikaliskt
        end
        bakaxel_snittstorheter
        bakaxel_dimensionering
        D_res(jv)  = D_krav;
        Dp_res(jv) = max(D_plast);
        Du_res(jv) = max(D_utm);
        k_res(jv)  = k_krit;
    end

    % Tabell i kommandofönstret
    fprintf('----- %s -----\n', studie{ip,3});
    fprintf('%10s %12s %16s\n', p_namn, 'D_krav [mm]', 'dim. lastfall');
    for jv = 1:numel(p_varde)
        if isnan(D_res(jv))
            fprintf('%10.3g %12s %16s\n', p_varde(jv), '-', 'ej fysikaliskt');
        else
            fprintf('%10.3g %12.1f %16s\n', p_varde(jv), D_res(jv)*1000, namn{k_res(jv)}(1));
        end
    end
    fprintf('\n');

    % Graf
    bakaxel_parametrar
    p_nom = eval(p_namn);                          % grundvärdet
    subplot(ceil(antal/2), 2, ip);
    plot(p_varde, D_res*1000, 'k-', 'LineWidth', 3);  hold on;
    plot(p_varde, Dp_res*1000, 'b--', p_varde, Du_res*1000, 'r-.', 'LineWidth', 1.5);
    D_nom = interp1(p_varde, D_res, p_nom);        % D vid grundvärdet
    plot(p_nom, D_nom*1000, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 7);
    grid on;  xlim([p_varde(1) p_varde(end)]);
    xlabel(studie{ip,3}); ylabel('D [mm]');
    if ip == 1
        legend('erforderlig D', 'krav plasticering', 'krav utmattning', 'grundvärde', ...
               'Location', 'east');
    end
end
