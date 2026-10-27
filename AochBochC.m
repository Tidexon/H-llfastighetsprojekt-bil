clear; clc; close all;

%% Parametrar


v     = 40/3.6;   % maxfart [m/s]  (100 km/h)
a1    = 6;         % acceleration [m/s^2]
a2    = 15;        % retardation [m/s^2]
R     = 10;        % kurvradie [m]
v_acc = 0;         % fart när accelerationen sker [m/s] (låg fart)

% Fordon
m     = 150;       % massa inkl. förare [kg]
g     = 9.81;      % tyngdacceleration [m/s^2]
rho   = 1.2;       % luftens densitet [kg/m^3]
c     = 0.3;       % luftmotståndskoefficient [-]
A     = 0.5;       % frontarea [m^2]
df    = 0.80;      % avstånd framaxel till tyngdpunkt [m]
db    = 0.30;      % avstånd bakaxel till tyngdpunkt [m]
h     = 0.45;      % tyngdpunktens höjd [m]
h1    = 0.20;      % luftmotståndets höjd över tyngdpunkten [m]

% Bakaxel, hjul och bromsar
L     = 1.10;      % axelns längd = spårvidd [m]
b1    = 0.15;      % avstånd hjul till lager [m]
bb    = 0.10;      % avstånd hjul till bromsskiva [m]
dh    = 0.30;      % hjuldiameter [m]
rb    = 0.08;      % bromsbackens radie på skivan [m]

%% LASTFALL A: ACCELERATION

FL_a = 0.5*rho*c*A*v_acc^2 % Luftmotstånd
FD_a = m*a1 + FL_a;       % Drivkraft

% Normalkrafter (bak och fram)
Nb_a = (m*g*df + FL_a*(h + h1) + m*a1*h) / (df + db);
Nf_a = m*g - Nb_a;

% Krafter och moment vid varje bakhjul
V_hjul_a = Nb_a/2;           % uppåt
F_hjul_a = FD_a/2;           % framåt
M_hjul_a = FD_a/2 * dh/2;    % moment kring axeln

% Lagerkrafter (lager A och B, på axeln)
R_vert_a = Nb_a/2;           % nedåt
R_hor_a  = FD_a/2;           % bakåt
R_ax_a   = 0;                % ingen axialkraft

% Motorns vridmoment
Mv_a = FD_a * dh/2;

fprintf('LASTFALL A: ACCELERATION \n');
fprintf('Luftmotstånd        F_L = %8.1f N\n', FL_a);
fprintf('Drivkraft           F_D = %8.1f N\n', FD_a);
fprintf('Normalkraft bak     N_b = %8.1f N\n', Nb_a);
fprintf('Normalkraft fram    N_f = %8.1f N\n', Nf_a);
fprintf('Per bakhjul:  %.1f N uppåt, %.1f N framåt, moment %.1f Nm\n', V_hjul_a, F_hjul_a, M_hjul_a);
fprintf('Per lager:    %.1f N nedåt, %.1f N bakåt, axiellt %.1f N\n', R_vert_a, R_hor_a, R_ax_a);
fprintf('Motorns vridmoment  M_v = %8.1f Nm\n', Mv_a);
if Nf_a < 0
    fprintf('VARNING: framhjulen lyfter (N_f < 0)\n');
end
fprintf('\n');

%% LASTFALL B: INBROMSNING 
% Luftmotstånd och bromskraft (vid maxfart)
FL_b = 0.5*rho*c*A*v^2;
FB_b = m*a2 - FL_b;

% Normalkrafter
Nb_b = (m*g*df + FL_b*(h + h1) - m*a2*h) / (df + db);
Nf_b = m*g - Nb_b;

% Krafter och moment vid varje bakhjul
V_hjul_b = Nb_b/2;           % uppåt
F_hjul_b = FB_b/2;           % bakåt
M_hjul_b = FB_b/2 * dh/2;    % moment kring axeln

% Bromsskivor (x = bb och x = L - bb)
Fb = FB_b*dh / (4*rb);       % friktionskraft per skiva, bakåt
Tb = Fb*rb;                  % bromsmoment per skiva

% Lagerkrafter
R_vert_b = Nb_b/2;           % nedåt
R_hor_b  = FB_b/2 + Fb;      % framåt
R_ax_b   = 0;

% Motorns vridmoment (motorn frikopplad)
Mv_b = 0;

fprintf(' LASTFALL B: INBROMSNING \n');
fprintf('Luftmotstånd        F_L = %8.1f N\n', FL_b);
fprintf('Bromskraft          F_B = %8.1f N\n', FB_b);
fprintf('Normalkraft bak     N_b = %8.1f N\n', Nb_b);
fprintf('Normalkraft fram    N_f = %8.1f N\n', Nf_b);
fprintf('Per bakhjul:  %.1f N uppåt, %.1f N bakåt, moment %.1f Nm\n', V_hjul_b, F_hjul_b, M_hjul_b);
fprintf('Per skiva:    F_b = %.1f N bakåt, T_b = %.1f Nm\n', Fb, Tb);
fprintf('Per lager:    %.1f N nedåt, %.1f N framåt, axiellt %.1f N\n', R_vert_b, R_hor_b, R_ax_b);
fprintf('Motorns vridmoment  M_v = %8.1f Nm\n', Mv_b);
fprintf('\n');,



gamma_krit = sqrt(g*L*R/(2*h)) / v;
gamma = gamma_krit;
if gamma > 1
    gamma = 1;               % kurvan kan tas i full fart
end
vc = gamma*v; 

% Luftmotstånd, drivkraft och centrifugalkraft för C
FL_c = 0.5*rho*c*A*vc^2;
FD_c = FL_c;
Fc   = m*vc^2 / R;

% Normalkrafter vid körning rakt fram med farten gamma*v
Nb_c = (m*g*df + FL_c*(h + h1)) / (df + db);
Nf_c = m*g - Nb_c;

% Vertikala krafter, inner- och yttersida
Vi = m*g/2 - Fc*h/L;
Vy = m*g/2 + Fc*h/L;
Vi = max(Vi, 0); 

% Vertikala krafter per hjul 
Vbi = Vi*Nb_c/(m*g);   Vby = Vy*Nb_c/(m*g);
Vfi = Vi*Nf_c/(m*g);   Vfy = Vy*Nf_c/(m*g);

% Horisontella krafter framn bak
Hb = Fc*df/(df + db);
Hf = Fc*db/(df + db);

% Horisontella krafter fram bak 
Hbi = Hb*Vi/(m*g);     Hby = Hb*Vy/(m*g);
Hfi = Hf*Vi/(m*g);     Hfy = Hf*Vy/(m*g);

% Moment vid bakhjulen cenreum
M_bi   = Hbi*dh/2;         
M_by   = Hby*dh/2;          
M_hjul_c = FD_c/2 * dh/2;   

% Lagerkrafter 
R_Ax = Hb;
R_By = (b1*Vbi - (L - b1)*Vby + dh/2*Hb) / (L - 2*b1);
R_Ay = -(Vbi + Vby) - R_By;
R_hor_c = FD_c/2;  

% Motorns vridmoment
Mv_c = FD_c * dh/2;

fprintf(' LASTFALL C: KURVTAGNING \n');
fprintf('Kurvfart            v_c = %8.1f km/h (gamma = %.3f)\n', vc*3.6, gamma);
fprintf('Bakhjul inner:  %.1f N uppåt, %.1f N inåt, böjmoment %.1f Nm\n', Vbi, Hbi, M_bi);
fprintf('Bakhjul ytter:  %.1f N uppåt, %.1f N inåt, böjmoment %.1f Nm\n', Vby, Hby, M_by);
fprintf('Per bakhjul:    %.1f N framåt, vridmoment %.2f Nm\n', FD_c/2, M_hjul_c);
fprintf('Lager A:        vertikalt %.1f N, axiellt %.1f N, %.1f N bakåt\n', R_Ay, R_Ax, R_hor_c);
fprintf('Lager B:        vertikalt %.1f N, %.1f N bakåt\n', R_By, R_hor_c);
fprintf('Motorns vridmoment  M_v = %8.2f Nm\n', Mv_c);
fprintf('\n');

% Kritisk fartfaktor som funktion av kurvradie (lastfall c)
R_plot     = linspace(5, 15, 100);
gamma_plot = sqrt(g*L*R_plot/(2*h)) / v;

subplot(1,2,2);
plot(R_plot, gamma_plot, 'LineWidth', 1.5); grid on;
xlabel('Kurvradie R [m]'); ylabel('\gamma_{krit} [-]');
title('Kritisk fartfaktor, lastfall c');
