% =====================================================================
%  BAKAXEL - DEL 3 (KAPITEL 3, PUNKT II-III): SPÄNNINGAR OCH SÄKERHETER
%
%  Räknar, för en given diameter D (variabeln D måste vara satt):
%   II.  nominella spänningar längs hela axeln
%   III. spänningar i ansatsen med spänningskoncentration (Kt)
%   och säkerheten mot plasticering och utmattning för varje lastfall.
%  Körs efter bakaxel_snittstorheter.m.
% =====================================================================

d = kvot*D;                        % diameter vid hjul och lager

%% ---------- Spänningskoncentrationsfaktorer i ansatsen ----------
if isempty(Kt_fast)
    % Kurvanpassning (Peterson) för axel med ansats och hålkäl.
    % t = h/rho1 och X = 2h/D, där h = (D - d)/2 är ansatsens höjd.
    hh = (D - d)/2;  t = hh/rho1;  st = sqrt(t);  X = 2*hh/D;
    if t <= 2
        Cd = [0.926+1.157*st-0.099*t, 0.012-3.036*st+0.961*t, -0.302+3.977*st-1.744*t, 0.365-2.098*st+0.878*t];
        Cb = [0.947+1.206*st-0.131*t, 0.022-3.405*st+0.915*t,  0.869+1.777*st-0.555*t, -0.810+0.422*st-0.260*t];
    else
        Cd = [1.200+0.860*st-0.022*t, -1.805-0.346*st-0.038*t, 2.198-0.486*st+0.165*t, -0.593-0.028*st-0.106*t];
        Cb = [1.232+0.832*st-0.008*t, -3.813+0.968*st-0.260*t, 7.423-4.868*st+0.869*t, -3.839+3.070*st-0.600*t];
    end
    Cv = [0.905+0.783*st-0.075*t, -0.437-1.969*st+0.553*t, 1.557+1.073*st-0.578*t, -1.061+0.171*st+0.086*t];
    Kt_drag = Cd(1) + Cd(2)*X + Cd(3)*X^2 + Cd(4)*X^3;
    Kt_boj  = Cb(1) + Cb(2)*X + Cb(3)*X^2 + Cb(4)*X^3;
    Kt_vrid = Cv(1) + Cv(2)*X + Cv(3)*X^2 + Cv(4)*X^3;
else
    Kt_drag = Kt_fast(1);  Kt_boj = Kt_fast(2);  Kt_vrid = Kt_fast(3);
end

% Kälkänslighet q (Neuber, stål) och kälfaktor Kf för utmattning
sqrt_a = 1.24 - 2.25e-3*sigma_B + 1.60e-6*sigma_B^2 - 4.11e-10*sigma_B^3;  % [sqrt(mm)]
q  = 1/(1 + sqrt_a/sqrt(rho1*1000));
Kf = 1 + q*(Kt_boj - 1);

%% ---------- Tvärsnittsstorheter ----------
dia = d + (D - d)*mitten;          % lokal diameter längs axeln
Ar  = pi*dia.^2/4;                 % area
Wb  = pi*dia.^3/32;                % böjmotstånd
Wv  = pi*dia.^3/16;                % vridmotstånd
Ad  = pi*d^2/4;  Wbd = pi*d^3/32;  Wvd = pi*d^3/16;   % i ansatsen (diameter d)

%% ---------- II. Nominella spänningar längs axeln [MPa] ----------
sig_N = zeros(3, numel(x));  sig_b = sig_N;  tau = sig_N;  sig_e = sig_N;
for k = 1:3
    sig_N(k,:) = abs(N_all(k,:))./Ar/1e6;          % från normalkraft
    sig_b(k,:) = Mb_all(k,:)./Wb/1e6;              % största böjspänning
    tau(k,:)   = abs(Mx_all(k,:))./Wv/1e6;         % största vridskjuvspänning
    sig_e(k,:) = sqrt((sig_N(k,:) + sig_b(k,:)).^2 + 3*tau(k,:).^2);  % von Mises
end

%% ---------- III. Ansatsen vid lager A och B [MPa] ----------
% Kolumn 1 = ansats vid lager A, kolumn 2 = ansats vid lager B
sig_ans = zeros(3,2);  tau_ans = sig_ans;  sige_ans = sig_ans;  sa_ans = sig_ans;
ians = [iA, iB];
for k = 1:3
    for j = 1:2
        ii = ians(j);
        sig_ans(k,j)  = (Kt_drag*abs(N_all(k,ii))/Ad + Kt_boj*Mb_all(k,ii)/Wbd)/1e6;
        tau_ans(k,j)  = Kt_vrid*abs(Mx_all(k,ii))/Wvd/1e6;
        sige_ans(k,j) = sqrt(sig_ans(k,j)^2 + 3*tau_ans(k,j)^2);
        sa_ans(k,j)   = Mb_all(k,ii)/Wbd/1e6;      % nominell växlande böjspänning
    end
end

%% ---------- Säkerheter för varje lastfall ----------
n_s = zeros(1,3);  n_u = zeros(1,3);
for k = 1:3
    % Plasticering: högsta av nominell spänning längs axeln och ansatsen
    n_s(k) = sigma_s / max([sig_e(k,:), sige_ans(k,:)]);
    % Utmattning: ansatsen (med Kf) och resten av axeln (utan Kf)
    n_u_ansats = lambda*delta*sigma_u / (Kf*max(sa_ans(k,:)));
    n_u_axel   = lambda*delta*sigma_u / max(sig_b(k,:));
    n_u(k) = min(n_u_ansats, n_u_axel);
end
