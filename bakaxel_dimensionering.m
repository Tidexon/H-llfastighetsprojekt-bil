% =====================================================================
%  BAKAXEL - DEL 4 (KAPITEL 3, PUNKT IV-V): DIMENSIONERING
%
%  Ökar D i steg om 0,1 mm och kör bakaxel_spanningar.m för varje D.
%   IV. minsta D där säkerheten mot plasticering n_s >= ns
%   V.  minsta D där säkerheten mot utmattning  n_u >= nu
%  Kt beror på rho1/d och ändras alltså med D, därför itereras det.
%  Körs efter bakaxel_snittstorheter.m.
% =====================================================================

D_lista = 0.010:0.0001:0.150;      % prövade diametrar [m]
D_plast = NaN(1,3);                % krav mot plasticering, per lastfall
D_utm   = NaN(1,3);                % krav mot utmattning, per lastfall

for D = D_lista
    bakaxel_spanningar
    for k = 1:3
        if isnan(D_plast(k)) && n_s(k) >= ns
            D_plast(k) = D;
        end
        if isnan(D_utm(k)) && n_u(k) >= nu
            D_utm(k) = D;
        end
    end
    if ~any(isnan([D_plast, D_utm]))
        break                      % alla krav uppfyllda
    end
end

if any(isnan([D_plast, D_utm]))
    D_krav = NaN;  D_vald = NaN;  k_krit = NaN;
    fprintf('VARNING: inget D mellan %.0f och %.0f mm uppfyller kraven.\n', ...
            D_lista(1)*1000, D_lista(end)*1000);
else
    D_krav = max([D_plast, D_utm]);              % erforderlig diameter
    D_vald = ceil(round(D_krav*1e4)/10)/1000;    % avrundat uppåt till hel mm
    [~, k_krit] = max(max(D_plast, D_utm));      % dimensionerande lastfall
end
