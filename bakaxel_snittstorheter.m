% =====================================================================
%  BAKAXEL - DEL 2 (KAPITEL 3, PUNKT I): SNITTSTORHETER
%
%  N, Ty, Tz, Mx, My, Mz längs axeln för lastfall a, b och c.
%  Snittstorheterna verkar på den positiva snittytan (normal i +x).
%  Mx är vridmomentet. Körs efter bakaxel_yttre_krafter.m.
% =====================================================================

% x-vektor. Punkterna strax innanför lagren, där ansatsen sitter, läggs
% till så att värdena där kan plockas ut exakt.
eps_x = 1e-6;
x  = unique([linspace(0, L, 1101), b1 + eps_x, L - b1 - eps_x]);
iA = find(abs(x - (b1 + eps_x)) < 1e-12);       % ansats vid lager A
iB = find(abs(x - (L - b1 - eps_x)) < 1e-12);   % ansats vid lager B
s  = L - x;                                     % avstånd från höger hjul

% Logiska vektorer (1 där villkoret gäller, annars 0) för axelns delar
vanster = x < b1;                  % vänster hjul - lager A
mitten  = x >= b1 & x <= L - b1;   % mellan lagren
hoger   = x > L - b1;              % lager B - höger hjul
hjul_v  = x < bb;                  % vänster hjul - vänster skiva
skiva_v = x >= bb & x < b1;        % vänster skiva - lager A
skiva_h = x > L - b1 & x <= L - bb;
hjul_h  = x > L - bb;

%% ---------- Lastfall a ----------
N_a  = zeros(size(x));
Ty_a = -Nb_a/2*vanster + Nb_a/2*hoger;
Tz_a =  FD_a/2*vanster - FD_a/2*hoger;
Mx_a = -FD_a*dh/4*(x < L/2) + FD_a*dh/4*(x >= L/2);
My_a = FD_a/2*(x.*vanster + b1*mitten + s.*hoger);
Mz_a = Nb_a/2*(x.*vanster + b1*mitten + s.*hoger);

%% ---------- Lastfall b ----------
N_b  = zeros(size(x));
Ty_b = -Nb_b/2*vanster + Nb_b/2*hoger;
Tz_b = -FB_b/2*hjul_v - (FB_b/2 + Fb)*skiva_v + (FB_b/2 + Fb)*skiva_h + FB_b/2*hjul_h;
Mx_b =  FB_b*dh/4*hjul_v - FB_b*dh/4*hjul_h;
My_b = -( FB_b/2*x.*hjul_v + (FB_b/2*x + Fb*(x - bb)).*skiva_v ...
        + (FB_b/2*b1 + Fb*(b1 - bb))*mitten ...
        + (FB_b/2*s + Fb*(s - bb)).*skiva_h + FB_b/2*s.*hjul_h );
Mz_b = Nb_b/2*(x.*vanster + b1*mitten + s.*hoger);

%% ---------- Lastfall c (innerhjul vid x = 0, ytterhjul vid x = L) ----------
N_c  = Hbi*vanster - Hby*(mitten | hoger);
Ty_c = -Vbi*vanster - (Vbi + R_Ay)*mitten + Vby*hoger;
Tz_c =  FD_c/2*vanster - FD_c/2*hoger;
Mx_c = -FD_c*dh/4*(x < L/2) + FD_c*dh/4*(x >= L/2);
My_c = FD_c/2*(x.*vanster + b1*mitten + s.*hoger);
Mz_c = (x*Vbi + Hbi*dh/2).*vanster ...
     + (x*Vbi + Hbi*dh/2 + (x - b1)*R_Ay).*mitten ...
     + (s*Vby - Hby*dh/2).*hoger;

%% ---------- Resulterande böjmoment (böjning i två plan) ----------
Mb_a = sqrt(My_a.^2 + Mz_a.^2);
Mb_b = sqrt(My_b.^2 + Mz_b.^2);
Mb_c = sqrt(My_c.^2 + Mz_c.^2);

% Samla lastfallen i matriser: rad 1 = a, rad 2 = b, rad 3 = c
N_all  = [N_a;  N_b;  N_c];
Mx_all = [Mx_a; Mx_b; Mx_c];
Mb_all = [Mb_a; Mb_b; Mb_c];
namn   = {'a (acceleration)', 'b (inbromsning)', 'c (kurvtagning)'};
