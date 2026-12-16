%% Laboratorio 1 - Pregunta 2: Estanques clarificadores interconectados
clear; clc; close all;

%% Parametros
A1 = 2.0;  A2 = 1.0;            % areas [m^2]
R12 = 2.0;                      % resistencia de interconexion [s/m^2]
Rs1 = 2.0;  Rs2 = 2.0;          % resistencias de descarga [s/m^2]

%% Espacio de estados  x = [h1; h2]
A = [-(1/R12 + 1/Rs1)/A1,   1/(R12*A1);
      1/(R12*A2),          -(1/R12 + 1/Rs2)/A2];
B = [1/A1; 0];
C = eye(2);
D = [0; 0];
sys = ss(A, B, C, D);

A, B, C, D
polos = eig(A)
ganancia = dcgain(sys)          % niveles finales para u = 1

t = (0:0.01:25)';

%% 1. Respuesta al escalon (u = 1 m^3/s)
y_esc = step(sys, t);
figure;
plot(t, y_esc, 'LineWidth', 2); grid on;
xlabel('Tiempo t [s]'); ylabel('Nivel [m]');
title('Respuesta al escalon unitario');
legend('h_1(t)', 'h_2(t)', 'Location', 'best');
exportgraphics(gcf, 'fig_p2_escalon.png', 'Resolution', 300);

%% 2. Respuesta al impulso (purga repentina)
y_imp = impulse(sys, t);
figure;
plot(t, y_imp, 'LineWidth', 2); grid on;
xlabel('Tiempo t [s]'); ylabel('Nivel [m]');
title('Respuesta al impulso');
legend('h_1(t)', 'h_2(t)', 'Location', 'best');
exportgraphics(gcf, 'fig_p2_impulso.png', 'Resolution', 300);

%% 3. Entrada variable con lsim
u = 2*sin(0.4*t) + 2.5;
y_var = lsim(sys, u, t);
figure;
subplot(2,1,1);
plot(t, u, 'k', 'LineWidth', 2); grid on;
xlabel('Tiempo t [s]'); ylabel('u(t) [m^3/s]');
title('Caudal de entrada');
subplot(2,1,2);
plot(t, y_var, 'LineWidth', 2); grid on;
xlabel('Tiempo t [s]'); ylabel('Nivel [m]');
title('Niveles ante entrada variable');
legend('h_1(t)', 'h_2(t)', 'Location', 'best');
exportgraphics(gcf, 'fig_p2_entrada_variable.png', 'Resolution', 300);

%% 4. Sensibilidad a las resistencias (Tabla 1 del informe)
% Se varia una resistencia a la vez (el resto queda en 2 s/m^2) y se calculan
% los niveles de equilibrio para u = 1 m^3/s y la constante de tiempo dominante.
casos = {'Base',     2, 2, 2;
         'R12 = 1',  1, 2, 2;
         'R12 = 4',  4, 2, 2;
         'Rs1 = 4',  2, 4, 2;
         'Rs2 = 4',  2, 2, 4};
fprintf('\n%-10s %8s %8s %10s %8s\n', 'Caso', 'h1 [m]', 'h2 [m]', 'polo lento', 'tau [s]');
for k = 1:size(casos, 1)
    [r12, rs1, rs2] = casos{k, 2:4};
    Ak = [-(1/r12 + 1/rs1)/A1,   1/(r12*A1);
           1/(r12*A2),          -(1/r12 + 1/rs2)/A2];
    sk = ss(Ak, B, C, D);
    heq = dcgain(sk);                   % niveles de equilibrio para u = 1
    pk  = eig(Ak);
    plento = max(real(pk));             % polo mas cercano al eje imaginario
    fprintf('%-10s %8.2f %8.2f %10.3f %8.2f\n', casos{k,1}, heq(1), heq(2), plento, -1/plento);
end
