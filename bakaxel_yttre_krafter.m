% =====================================================================
%  BAKAXEL - DEL 1 (KAPITEL 2): YTTRE KRAFTER
%
%  Krafter mellan hjul och mark, krafter vid bromsskivor och lager samt
%  motorns vridmoment, för lastfall a, b och c.
%  Körs från bakaxel.m eller bakaxel_parameterstudie.m.
%
%  Riktningar: "uppåt" = +y, "bakåt" = +z, x längs axeln från vänster hjul.
%  Lagerkrafterna är krafter SOM VERKAR PÅ AXELN.
% =====================================================================

v = v_kmh/3.6;                     % maxfart [m/s]

%% ---------- Lastfall a: acceleration ----------
FL_a = 0.5*rho*c*A*v_acc^2;        % luftmotstånd
FD_a = m*a1 + FL_a;                % total drivkraft (Newton 2 i x-led)

% Momentjämvikt kring främre kontaktpunkten ger bakre normalkraften
Nb_a = (m*g*df + FL_a*(h + h1) + m*a1*h) / (df + db);
Nf_a = m*g - Nb_a;

Mv_a     = FD_a*dh/2;              % motorns vridmoment
R_vert_a = Nb_a/2;                 % per lager, nedåt
R_hor_a  = FD_a/2;                 % per lager, bakåt

%% ---------- Lastfall b: inbromsning från maxfart ----------
FL_b = 0.5*rho*c*A*v^2;
FB_b = m*a2 - FL_b;                % bromskraft från marken (luften hjälper till)

Nb_b = (m*g*df + FL_b*(h + h1) - m*a2*h) / (df + db);
Nf_b = m*g - Nb_b;

Fb       = FB_b*dh/(4*rb);         % friktionskraft per bromsskiva, bakåt
Tb       = Fb*rb;                  % bromsmoment per skiva
R_vert_b = Nb_b/2;                 % per lager, nedåt
R_hor_b  = FB_b/2 + Fb;            % per lager, framåt
Mv_b     = 0;                      % motorn frikopplad

%% ---------- Lastfall c: kurvtagning ----------
% Största fart där innerhjulen precis behåller markkontakten
gamma_krit = sqrt(g*L*R/(2*h)) / v;
gamma = min(1, gamma_krit);        % högst maxfarten
vc    = gamma*v;

FL_c = 0.5*rho*c*A*vc^2;
FD_c = FL_c;                       % konstant fart: drivkraft = luftmotstånd
Fc   = m*vc^2/R;                   % centrifugalkraft

% Normalkrafter fram/bak som vid körning rakt fram
Nb_c = (m*g*df + FL_c*(h + h1)) / (df + db);
Nf_c = m*g - Nb_c;

% Inner-/yttersida (momentjämvikt kring fordonets längsaxel)
Vi = max(m*g/2 - Fc*h/L, 0);       % max(...,0) tar bort avrundningsfel
Vy = m*g/2 + Fc*h/L;

% Fördelning på bakhjulen. Antagande: samma fördelning fram/bak på båda
% sidor, och sidkraften fördelas som vertikalkraften mellan inner/ytter.
Vbi = Vi*Nb_c/(m*g);   Vby = Vy*Nb_c/(m*g);
Hb  = Fc*df/(df + db);             % sidkraft på bakre hjulparet
Hbi = Hb*Vi/(m*g);     Hby = Hb*Vy/(m*g);

% Lagerkrafter. Bara lager A (x = b1) tar axialkraft.
R_Ax = Hb;
R_By = (b1*Vbi - (L - b1)*Vby + dh/2*Hb) / (L - 2*b1);
R_Ay = -(Vbi + Vby) - R_By;
R_z_c = FD_c/2;                    % per lager, bakåt
Mv_c  = FD_c*dh/2;
