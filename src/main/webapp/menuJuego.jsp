<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, config.Conexion, java.util.*" %>
<%
    HttpSession sesion = request.getSession(false);
    if (sesion == null || sesion.getAttribute("nombreUsuario") == null 
        || !sesion.getAttribute("rolUsuario").toString().equals("ESTUDIANTE")) {
        response.sendRedirect("login.jsp");
        return;
    }

    int    idEstudiante     = (Integer) sesion.getAttribute("idUsuario");
    String nombreEstudiante = (String)  sesion.getAttribute("nombreUsuario");

    // ── Umbrales (deben coincidir con GuardarProgresoServlet) ─────────────────
    final int XP_DESBLOQUEA_RESTAS = 100;
    final int XP_DESBLOQUEA_MULTI  = 200;
    // ─────────────────────────────────────────────────────────────────────────

    int nivelTotal    = 0;
    int puntosTotales = 0;
    int xpSumas       = 0;
    int xpRestas      = 0;
    int xpMulti       = 0;

    Conexion conConfig = new Conexion();
    Connection cn      = null;
    PreparedStatement ps = null;
    ResultSet rs         = null;

    try {
        cn = conConfig.getConnection();
        String sql = "SELECT tipo_operacion, nivel_actual, puntaje_acumulado "
                   + "FROM progreso WHERE id_usuario = ?";
        ps = cn.prepareStatement(sql);
        ps.setInt(1, idEstudiante);
        rs = ps.executeQuery();

        while (rs.next()) {
            String tipo = rs.getString("tipo_operacion");
            int    xp   = rs.getInt("puntaje_acumulado");
            int    nvl  = rs.getInt("nivel_actual");

            puntosTotales += xp;
            if (nvl > nivelTotal) nivelTotal = nvl;

            if ("SUMAS".equals(tipo))         xpSumas  = xp;
            else if ("RESTAS".equals(tipo))   xpRestas = xp;
            else if ("MULTIPLICACION".equals(tipo)) xpMulti = xp;
        }
        if (nivelTotal == 0) nivelTotal = 1;

    } catch (Exception e) {
        System.err.println("Error al cargar progreso: " + e.getMessage());
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (ps != null) ps.close(); } catch (Exception e) {}
        try { if (cn != null) cn.close(); } catch (Exception e) {}
    }

    // ── Desbloqueo basado en XP, no en si existe la fila ─────────────────────
    boolean restasBloqueado = xpSumas  <  XP_DESBLOQUEA_RESTAS;
    boolean multiBloqueado  = xpRestas <  XP_DESBLOQUEA_MULTI;
    int faltanRestas = Math.max(0, XP_DESBLOQUEA_RESTAS - xpSumas);
    int faltanMulti  = Math.max(0, XP_DESBLOQUEA_MULTI  - xpRestas);
    // ─────────────────────────────────────────────────────────────────────────
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Aventura Matemática | Mapa</title>
    <link rel="stylesheet" href="recursos/css/juego.css">
    <style>
        .accessibility-bar {
            position: fixed; top: 0; left: 0;
            width: 100%; background: rgba(0,0,0,0.8);
            padding: 8px; text-align: center; z-index: 100;
            display: flex; justify-content: center; gap: 10px; flex-wrap: wrap;
        }
        .btn-access {
            background: #f1c40f; color: #000; border: none;
            padding: 6px 14px; border-radius: 5px; font-weight: bold;
            cursor: pointer; font-size: 0.8rem; transition: 0.2s;
        }
        .btn-access:hover  { background: #fff; }
        .btn-access:focus  { outline: 3px solid #fff; outline-offset: 2px; }

        body.high-contrast { background: #000 !important; color: #ffff00 !important; }
        body.high-contrast .hero-header  { background: #000 !important; border: 2px solid #ffff00 !important; }
        body.high-contrast .world-card   { background: #000 !important; border: 2px solid #ffff00 !important; color: #ffff00 !important; }
        body.high-contrast .world-card p { color: #ffff00 !important; }
        body.high-contrast .btn-play     { border-color: #ffff00 !important; color: #ffff00 !important; }

        body.text-large .world-card h3 { font-size: 1.6rem !important; }
        body.text-large .world-card p  { font-size: 1.1rem !important; }
        body.text-large .stat-value    { font-size: 2rem !important; }

        .audio-control {
            position: fixed; bottom: 20px; right: 20px; z-index: 100;
        }
        .audio-control button {
            background: rgba(255,255,255,0.15); color: #fff;
            border: 1px solid rgba(255,255,255,0.4);
            padding: 8px 16px; border-radius: 20px;
            cursor: pointer; font-size: 0.85rem; transition: 0.2s;
        }
        .audio-control button:hover { background: rgba(255,255,255,0.3); }
        .audio-control button:focus { outline: 3px solid #f1c40f; }

        body { padding-top: 50px; }

        /* ── Barra mini de XP en cada carta ── */
        .xp-mini {
            margin: 8px 0 4px;
            font-size: 0.75rem;
            color: #a0aec0;
            display: flex;
            justify-content: space-between;
        }
        .xp-barra-bg {
            height: 6px;
            background: rgba(255,255,255,0.12);
            border-radius: 10px;
            overflow: hidden;
            margin-bottom: 14px;
        }
        .xp-barra-fill {
            height: 100%;
            border-radius: 10px;
            transition: width 0.5s ease;
        }
        .xp-suma  { background: linear-gradient(90deg, #2ecc71, #27ae60); }
        .xp-resta { background: linear-gradient(90deg, #e74c3c, #c0392b); }
        .xp-multi { background: linear-gradient(90deg, #f1c40f, #e67e22); }

        .bloqueado-msg {
            font-size: 0.75rem;
            margin-top: 6px;
        }
    </style>
</head>
<body>

    <audio id="audioAmbiente" loop>
        <source src="recursos/multimedia/ambiente.mpeg" type="audio/mpeg">
    </audio>

    <!-- BARRA ACCESIBILIDAD -->
    <div class="accessibility-bar" role="toolbar" aria-label="Opciones de accesibilidad">
        <button class="btn-access" id="btnContraste" aria-label="Activar modo alto contraste">🎨 Alto Contraste</button>
        <button class="btn-access" id="btnTexto"    aria-label="Aumentar tamaño del texto">🔤 Texto Grande</button>
        <button class="btn-access" id="btnAudio"    aria-label="Activar música de fondo">🔊 Música</button>
    </div>

    <div class="audio-control">
        <button id="btnAudio2" aria-label="Controlar música">🔊 Música</button>
    </div>

    <!-- CABECERA -->
    <div class="hero-header" role="banner">
        <div class="hero-info">
            <span style="color:#a0aec0; font-size:0.85rem; text-transform:uppercase;">Héroe Logueado</span>
            <h2>⚔️ <%= nombreEstudiante %> 🛡️</h2>
        </div>
        <div class="hero-stats" aria-label="Estadísticas del jugador">
            <div class="stat-box" aria-label="Nivel actual">
                <div class="stat-label">Nivel</div>
                <div class="stat-value"><%= nivelTotal %></div>
            </div>
            <div class="stat-box" aria-label="Puntos acumulados">
                <div class="stat-label">Puntos</div>
                <div class="stat-value"><%= puntosTotales %> XP</div>
            </div>
            <a href="LogoutServlet" class="btn-logout-game" aria-label="Cerrar sesión">Cerrar Sesión</a>
        </div>
    </div>

    <!-- MUNDOS -->
    <div class="worlds-container" role="main">
        <h2>Selecciona tu Próximo Desafío</h2>
        <div class="grid-worlds">

            <!-- ── SUMAS (siempre disponible) ── -->
            <div class="world-card world-suma" role="article" aria-label="Mundo de Sumas">
                <div class="world-icon" aria-hidden="true">➕</div>
                <h3>Praderas de la Suma</h3>
                <p>Domina la adición combinando elementos y derrotando monstruos numéricos.</p>
                <div class="xp-mini">
                    <span>XP Sumas</span>
                    <span><%= xpSumas %> XP</span>
                </div>
                <div class="xp-barra-bg">
                    <div class="xp-barra-fill xp-suma"
                         style="width:<%= Math.min(xpSumas * 100 / XP_DESBLOQUEA_RESTAS, 100) %>%"></div>
                </div>
                <a href="juego.jsp?op=SUMAS" class="btn-play" aria-label="Iniciar reto de sumas">
                    Iniciar Reto
                </a>
            </div>

            <!-- ── RESTAS ── -->
            <div class="world-card world-resta" role="article"
                 aria-label="Mundo de Restas, <%= restasBloqueado ? "bloqueado" : "disponible" %>">
                <div class="world-icon" aria-hidden="true">➖</div>
                <h3>Valle de la Resta</h3>
                <p>Aprende a sustraer obstáculos del camino para equilibrar las ecuaciones mágicas.</p>
                <div class="xp-mini">
                    <span>XP Sumas (desbloquea restas)</span>
                    <span><%= xpSumas %> / <%= XP_DESBLOQUEA_RESTAS %> XP</span>
                </div>
                <div class="xp-barra-bg">
                    <div class="xp-barra-fill xp-resta"
                         style="width:<%= Math.min(xpSumas * 100 / XP_DESBLOQUEA_RESTAS, 100) %>%"></div>
                </div>
                <% if (!restasBloqueado) { %>
                    <a href="juego.jsp?op=RESTAS" class="btn-play" aria-label="Iniciar reto de restas">
                        Iniciar Reto
                    </a>
                <% } else { %>
                    <span class="btn-play" style="opacity:0.5; cursor:not-allowed;"
                          aria-disabled="true" aria-label="Bloqueado">
                        🔒 Bloqueado
                    </span>
                    <p class="bloqueado-msg" style="color:#e74c3c;">
                        Faltan <%= faltanRestas %> XP en Sumas para desbloquear
                    </p>
                <% } %>
            </div>

            <!-- ── MULTIPLICACION ── -->
            <div class="world-card world-multi" role="article"
                 aria-label="Mundo de Multiplicación, <%= multiBloqueado ? "bloqueado" : "disponible" %>">
                <div class="world-icon" aria-hidden="true">✖️</div>
                <h3>Montañas de Multiplicar</h3>
                <p>El desafío definitivo para duplicar tus fuerzas y resolver matrices complejas.</p>
                <div class="xp-mini">
                    <span>XP Restas (desbloquea multi)</span>
                    <span><%= xpRestas %> / <%= XP_DESBLOQUEA_MULTI %> XP</span>
                </div>
                <div class="xp-barra-bg">
                    <div class="xp-barra-fill xp-multi"
                         style="width:<%= Math.min(xpRestas * 100 / XP_DESBLOQUEA_MULTI, 100) %>%"></div>
                </div>
                <% if (!multiBloqueado) { %>
                    <a href="juego.jsp?op=MULTIPLICACION" class="btn-play" aria-label="Iniciar reto de multiplicación">
                        Iniciar Reto
                    </a>
                <% } else { %>
                    <span class="btn-play" style="opacity:0.5; cursor:not-allowed;"
                          aria-disabled="true" aria-label="Bloqueado">
                        🔒 Bloqueado
                    </span>
                    <p class="bloqueado-msg" style="color:#f1c40f;">
                        Faltan <%= faltanMulti %> XP en Restas para desbloquear
                    </p>
                <% } %>
            </div>

        </div>
    </div>

    <script>
        const audio = document.getElementById('audioAmbiente');
        let audioActivo = false;

        function toggleAudio(btn1, btn2) {
            if (!audioActivo) {
                audio.play();
                btn1.textContent = '🔇 Silenciar';
                if (btn2) btn2.textContent = '🔇 Silenciar';
                audioActivo = true;
            } else {
                audio.pause();
                btn1.textContent = '🔊 Música';
                if (btn2) btn2.textContent = '🔊 Música';
                audioActivo = false;
            }
        }

        const b1 = document.getElementById('btnAudio');
        const b2 = document.getElementById('btnAudio2');
        b1.addEventListener('click', () => toggleAudio(b1, b2));
        b2.addEventListener('click', () => toggleAudio(b2, b1));

        document.getElementById('btnContraste').addEventListener('click', () => {
            document.body.classList.toggle('high-contrast');
            const a = document.body.classList.contains('high-contrast');
            document.getElementById('btnContraste').textContent = a ? '🎨 Contraste Normal' : '🎨 Alto Contraste';
        });

        document.getElementById('btnTexto').addEventListener('click', () => {
            document.body.classList.toggle('text-large');
            const a = document.body.classList.contains('text-large');
            document.getElementById('btnTexto').textContent = a ? '🔤 Texto Normal' : '🔤 Texto Grande';
        });
    </script>

</body>
</html>
