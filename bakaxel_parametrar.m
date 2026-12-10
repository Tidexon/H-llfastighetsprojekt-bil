% =====================================================================
%  BAKAXEL - INDATA
%  SE1010 Hållfasthetslära gk med projekt, projekt 215
%
%  Det här är den enda filen som behöver ändras. Alla andra filer läser
%  sina värden härifrån. Kör sedan bakaxel.m (en beräkning) eller
%  bakaxel_parameterstudie.m (diametern för olika parametervärden).
% =====================================================================

%% Belastning (tabell 1)
v_kmh = 100;       % maxfart [km/h]
a1    = 6;         % acceleration, lastfall a [m/s^2]
a2    = 15;        % retardation, lastfall b [m/s^2]
R     = 10;        % kurvradie, lastfall c [m]
v_acc = 0;         % fart när accelerationen sker [m/s] (låg fart)

%% Fordon
m     = 150;       % massa inkl. förare [kg]
g     = 9.81;      % tyngdacceleration [m/s^2]
rho   = 1.2;       % luftens densitet [kg/m^3]
c     = 0.3;       % luftmotståndskoefficient [-]
A     = 0.5;       % frontarea [m^2]
df    = 0.80;      % avstånd framaxel - tyngdpunkt [m]
db    = 0.30;      % avstånd bakaxel - tyngdpunkt [m]
h     = 0.45;      % tyngdpunktens höjd [m]
h1    = 0.20;      % luftmotståndets angreppspunkt över tyngdpunkten [m]

%% Bakaxel, hjul och bromsar
L     = 1.10;      % axelns längd = spårvidd [m]
b1    = 0.15;      % avstånd hjul - lager [m]
bb    = 0.10;      % avstånd hjul - bromsskiva [m]  (bb < b1)
dh    = 0.30;      % hjuldiameter [m]
rb    = 0.08;      % bromsbackens position på skivan [m]  (< 0.35*dh)
rho1  = 0.002;     % kälradie i ansatsen [m]  (1-4 mm)
kvot  = 0.6;       % d = kvot*D (diameter vid hjul och lager)

%% Material - KONTROLLERA MOT FORMELSAMLINGEN FÖR ERT VALDA STÅL
% (typvärden för ett seghärdat stål, t.ex. SS 2541-03)
sigma_s = 700;     % sträckgräns [MPa]
sigma_B = 900;     % brottgräns [MPa]  (används bara för kälkänsligheten q)
sigma_u = 400;     % utmattningsgräns, växlande böjning [MPa]
lambda  = 0.85;    % ytfaktor (svarvad yta)
delta   = 0.90;    % storleksfaktor

%% Säkerhetsfaktorer
ns = 2.5;          % mot plastisk deformation
nu = 2.0;          % mot utmattning

%% Val
% Spänningskoncentrationsfaktorer avlästa i formelsamlingen:
% [Kt_drag Kt_böj Kt_vrid]. Lämna tom, [], för att i stället räkna dem
% med kurvanpassning (Peterson). Fasta värden gäller bara för den D/d och
% rho1/d de lästes av för.
Kt_fast = [];

% Diameter [m] som spänningarna i graferna ritas för.
% [] = använd den diameter som dimensioneringen ger.
D_graf = 0.030;
