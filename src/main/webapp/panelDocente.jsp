<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, config.Conexion" %>
<%
    HttpSession sesion = request.getSession(false);
    String rol   = (sesion != null) ? (String) sesion.getAttribute("rolUsuario") : null;
    Integer idRol = (sesion != null) ? (Integer) sesion.getAttribute("idRol") : null;
    String nombreDocente = (sesion != null) ? (String) sesion.getAttribute("nombreUsuario") : null;

    if (rol == null || (!rol.equalsIgnoreCase("DOCENTE") && !rol.equalsIgnoreCase("ADMIN"))) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Panel Docente - Aventura Matemática</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }

        body { background: #f4f6f9; color: #333; }

        /* NAVBAR */
        .topnav {
            background: #1e3c72;
            padding: 12px 30px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            border-bottom: 3px solid #f1c40f;
            width: 100%;
        }
        .topnav-left { display: flex; align-items: center; gap: 10px; }
        .topnav-left .titulo { color: #4facfe; font-size: 1.1rem; font-weight: bold; }
        .topnav-left .bienvenido { color: #aaa; font-size: 0.85rem; }
        .topnav-left .bienvenido strong { color: #fff; }
        .topnav-left .rol { color: #aaa; font-size: 0.8rem; }

        .topnav-center { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
        .topnav-right  { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }

        .btn-access {
            background: #f1c40f; color: #000; border: none;
            padding: 6px 12px; border-radius: 5px; font-weight: bold;
            cursor: pointer; font-size: 0.78rem; transition: 0.2s;
        }
        .btn-access:hover { background: #fff; }
        .btn-access:focus { outline: 3px solid #fff; outline-offset: 2px; }

        /* CONTENIDO */
        .main-content { padding: 35px 40px; }

        h1 { margin-bottom: 25px; color: #1e3c72; font-size: 1.8rem; }

        /* TARJETAS */
        .dashboard-cards { display: flex; gap: 20px; margin-bottom: 30px; flex-wrap: wrap; }
        .card {
            background: white; flex: 1; min-width: 180px;
            padding: 20px; border-radius: 8px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.05);
            border-left: 5px solid #4facfe;
        }
        .card h3 { font-size: 0.85rem; color: #777; text-transform: uppercase; margin-bottom: 5px; }
        .card p  { font-size: 1.8rem; font-weight: bold; color: #1e3c72; margin: 0; }

        /* TABLAS */
        .table-container {
            background: white; padding: 20px; border-radius: 8px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.05); margin-bottom: 30px;
        }
        .table-container h2 { font-size: 1.1rem; margin-bottom: 15px; color: #333; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { padding: 12px 15px; text-align: left; border-bottom: 1px solid #ddd; }
        th { background: #f8f9fa; color: #1e3c72; font-weight: 600; }
        tr:hover { background: #f1f5f9; }

        .badge-op { padding: 5px 10px; border-radius: 10px; font-size: 0.8rem; font-weight: bold; }
        .badge-sumas  { background: #d4edda; color: #155724; }
        .badge-restas { background: #f8d7da; color: #721c24; }
        .badge-multi  { background: #fff3cd; color: #856404; }

        /* ALTO CONTRASTE */
        body.high-contrast { background: #000 !important; color: #ffff00 !important; }
        body.high-contrast .table-container,
        body.high-contrast .card { background: #111 !important; border-color: #ffff00 !important; color: #ffff00 !important; }
        body.high-contrast th { background: #222 !important; color: #ffff00 !important; }
        body.high-contrast tr:hover { background: #333 !important; }
        body.high-contrast td { color: #ffff00 !important; }

        /* TEXTO GRANDE */
        body.text-large td, body.text-large th { font-size: 1.1rem !important; }
        body.text-large .card p { font-size: 2.2rem !important; }

        /* AUDIO FLOTANTE */
        .audio-control {
            position: fixed; bottom: 20px; right: 20px; z-index: 100;
        }
        .audio-control button {
            background: #1e3c72; color: #fff;
            border: 1px solid #4facfe; padding: 8px 16px;
            border-radius: 20px; cursor: pointer; font-size: 0.85rem; transition: 0.2s;
        }
        .audio-control button:hover { background: #2a5298; }
        .audio-control button:focus { outline: 3px solid #f1c40f; }
    </style>
</head>
<body>

	<!-- AUDIO -->
	<audio id="audioAmbiente" loop>
	    <source src="recursos/multimedia/ambiente.mpeg" type="audio/mpeg">
	</audio>
	
	<div class="audio-control">
	    <button id="btnMusica" onclick="toggleAudio()" aria-label="Controlar música">🔊 Música</button>
	</div>

    <!-- NAVBAR -->
    <nav class="topnav" role="navigation" aria-label="Menú principal">
        <div class="topnav-left">
            <span class="titulo">🎓 Panel Docente</span>
            <span class="bienvenido">| Bienvenido, <strong><%= nombreDocente %></strong></span>
            <span class="rol">· Rol: <%= rol %></span>
        </div>
        <div class="topnav-center" role="toolbar" aria-label="Opciones de accesibilidad">
            <button class="btn-access" id="btnContraste">🎨 Alto Contraste</button>
            <button class="btn-access" id="btnTexto">🔤 Texto Grande</button>
            <button class="btn-access" id="btnAudio">🔊 Música</button>
        </div>
        <div class="topnav-right">
            <% if ((idRol != null && idRol == 1) || "ADMIN".equalsIgnoreCase(rol)) { %>
                <a href="adminGestion.jsp" class="btn btn-warning btn-sm">⚙️ Panel Admin</a>
            <% } %>
            <a href="menuJuego.jsp" class="btn btn-secondary btn-sm">🗺️ Ir al Mapa</a>
            <a href="LogoutServlet"  class="btn btn-danger btn-sm">🚪 Cerrar Sesión</a>
        </div>
    </nav>

    <!-- CONTENIDO -->
    <div class="main-content" role="main">
        <h1>📊 Seguimiento Académico</h1>

        <%
            int totalEstudiantes = 0, totalPartidas = 0, mejorPuntaje = 0;
            Conexion conConfig = new Conexion();
            Connection cn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            try {
                cn = conConfig.getConnection();
                rs = cn.createStatement().executeQuery("SELECT COUNT(*) FROM usuarios WHERE id_rol = 2");
                if (rs.next()) totalEstudiantes = rs.getInt(1); rs.close();
                rs = cn.createStatement().executeQuery("SELECT COUNT(*) FROM progreso");
                if (rs.next()) totalPartidas = rs.getInt(1); rs.close();
                rs = cn.createStatement().executeQuery("SELECT MAX(puntaje_acumulado) FROM progreso");
                if (rs.next()) mejorPuntaje = rs.getInt(1); rs.close();
        %>

        <div class="dashboard-cards" role="region" aria-label="Resumen estadístico">
            <div class="card">
                <h3>Total Estudiantes</h3>
                <p><%= totalEstudiantes %></p>
            </div>
            <div class="card">
                <h3>Partidas Jugadas</h3>
                <p><%= totalPartidas %></p>
            </div>
            <div class="card">
                <h3>Mejor Puntaje</h3>
                <p><%= mejorPuntaje %> XP</p>
            </div>
        </div>

        <div class="table-container" role="region" aria-label="Progreso de estudiantes">
            <h2>Progreso por Estudiante</h2>
            <table>
                <thead>
                    <tr>
                        <th>Estudiante</th>
                        <th>Operación</th>
                        <th>Nivel</th>
                        <th>Puntaje XP</th>
                        <th>Última Partida</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        ps = cn.prepareStatement(
                            "SELECT u.nombre, u.apellido, p.tipo_operacion, p.nivel_actual, " +
                            "p.puntaje_acumulado, p.fecha_partida FROM usuarios u " +
                            "JOIN progreso p ON u.id_usuario = p.id_usuario " +
                            "WHERE u.id_rol = 2 ORDER BY p.puntaje_acumulado DESC");
                        rs = ps.executeQuery();
                        while (rs.next()) {
                            String op = rs.getString("tipo_operacion");
                            String bc = op.equals("SUMAS") ? "badge-sumas" : op.equals("RESTAS") ? "badge-restas" : "badge-multi";
                    %>
                    <tr>
                        <td><strong><%= rs.getString("nombre") %> <%= rs.getString("apellido") %></strong></td>
                        <td><span class="badge-op <%= bc %>"><%= op %></span></td>
                        <td>Nivel <%= rs.getInt("nivel_actual") %></td>
                        <td><strong><%= rs.getInt("puntaje_acumulado") %> XP</strong></td>
                        <td style="font-size:0.85rem; color:#777;">
                            <%= rs.getTimestamp("fecha_partida") != null ?
                                rs.getTimestamp("fecha_partida").toString().substring(0,16) : "Sin partidas" %>
                        </td>
                    </tr>
                    <%
                        }
                    } catch (Exception e) {
                        System.err.println("Error panelDocente: " + e.getMessage());
                    } finally {
                        try { if (rs!=null) rs.close(); if (ps!=null) ps.close(); if (cn!=null) cn.close(); }
                        catch (Exception e) { e.printStackTrace(); }
                    }
                    %>
                </tbody>
            </table>
        </div>
    </div>

    <script>
    const audio = document.getElementById('audioAmbiente');
    let audioActivo = false;

    function toggleAudio() {
        if (!audioActivo) {
            audio.play().catch(e => console.log('Audio bloqueado:', e));
            document.getElementById('btnMusica').textContent = '🔇 Silenciar';
            // También actualiza el botón del navbar si existe
            const btnNav = document.getElementById('btnAudio');
            if (btnNav) btnNav.textContent = '🔇 Silenciar';
            audioActivo = true;
        } else {
            audio.pause();
            document.getElementById('btnMusica').textContent = '🔊 Música';
            const btnNav = document.getElementById('btnAudio');
            if (btnNav) btnNav.textContent = '🔊 Música';
            audioActivo = false;
        }
    }

    // Conectar también el botón del navbar
    const btnNav = document.getElementById('btnAudio');
    if (btnNav) btnNav.addEventListener('click', toggleAudio);
    </script>
</body>
</html>