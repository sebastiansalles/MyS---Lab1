%% Laboratorio 1 - Pregunta 1: RENC, RESC, respuesta total y estabilidad
% Sistema:  3y'' + 6y' + 15y = 30u   ->   y'' + 2y' + 5y = 10u
% Condiciones iniciales: y(0) = -2,  y'(0) = 4
clear; clc; close all;

%% 1. Espacio de estados  (x1 = y, x2 = y')
A = [0 1; -5 -2];
B = [0; 10];
C = [1 0];
D = 0;
sys = ss(A, B, C, D);
x0 = [-2; 4];

polos = eig(A)              % deben ser -1 +/- 2i

%% 2. Simulacion numerica
t = (0:0.01:8)';
u = ones(size(t));          % escalon unitario

y_renc  = initial(sys, x0, t);      % entrada cero
y_resc  = step(sys, t);             % estado cero
y_total = lsim(sys, u, t, x0);      % entrada escalon + condiciones iniciales

%% 3. Soluciones analiticas (desarrollo a mano)
yt_renc  = exp(-t).*(-2*cos(2*t) + sin(2*t));
yt_resc  = 2 - exp(-t).*(2*cos(2*t) + sin(2*t));
yt_total = 2 - 4*exp(-t).*cos(2*t);

%% 4. Graficos comparativos
numericas = {y_renc, y_resc, y_total};
teoricas  = {yt_renc, yt_resc, yt_total};
titulos   = {'Respuesta de entrada cero (RENC)', ...
             'Respuesta de estado cero (RESC)', ...
             'Respuesta total'};

figure;
for k = 1:3
    subplot(3,1,k);
    plot(t, numericas{k}, 'b', 'LineWidth', 2); hold on;
    plot(t, teoricas{k}, 'r--', 'LineWidth', 1.5);
    grid on;
    title(titulos{k});
    xlabel('Tiempo t [s]');
    ylabel('y(t)');
    legend('MATLAB (numerica)', 'Analitica', 'Location', 'best');
end
exportgraphics(gcf, 'fig_p1_comparacion.png', 'Resolution', 300);   % guarda la figura para el informe

%% 5. Polos en el plano s
figure;
plot(real(polos), imag(polos), 'rx', 'MarkerSize', 14, 'LineWidth', 2);
grid on; hold on;
xline(0, 'k'); yline(0, 'k');
xlim([-2 1]); ylim([-3 3]);
xlabel('Eje real \sigma'); ylabel('Eje imaginario j\omega');
title('Ubicacion de los polos en el plano s');
exportgraphics(gcf, 'fig_p1_polos.png', 'Resolution', 300);

%% 6. Error maximo entre analitica y numerica
fprintf('Error max. RENC:  %.2e\n', max(abs(y_renc  - yt_renc)));
fprintf('Error max. RESC:  %.2e\n', max(abs(y_resc  - yt_resc)));
fprintf('Error max. total: %.2e\n', max(abs(y_total - yt_total)));
