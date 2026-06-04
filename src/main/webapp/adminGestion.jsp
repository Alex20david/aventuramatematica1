<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, config.Conexion" %>
<%
    HttpSession sesion = request.getSession(false);
    Integer idRol = (sesion != null) ? (Integer) sesion.getAttribute("idRol") : null;
    String rol    = (sesion != null) ? (String)  sesion.getAttribute("rolUsuario") : null;

    if (idRol == null || idRol != 1) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Panel Admin - Aventura Matemática</title>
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
        .topnav-left .titulo { color: #f1c40f; font-size: 1.1rem; font-weight: bold; }
        .topnav-left .sub    { color: #aaa; font-size: 0.85rem; }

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

        /* ALTO CONTRASTE */
        body.high-contrast { background: #000 !important; color: #ffff00 !important; }
        body.high-contrast .table-container { background: #111 !important; border: 2px solid #ffff00 !important; }
        body.high-contrast th { background: #222 !important; color: #ffff00 !important; }
        body.high-contrast tr:hover { background: #333 !important; }
        body.high-contrast td { color: #ffff00 !important; }

        /* TEXTO GRANDE */
        body.text-large td, body.text-large th { font-size: 1.1rem !important; }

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

    <audio id="audioAmbiente" loop>
        <source src="recursos/multimedia/ambiente.mpeg" type="audio/mpeg">
    </audio>

    <div class="audio-control">
        <button id="btnAudio2" aria-label="Controlar música">🔊 Música</button>
    </div>

    <!-- NAVBAR -->
    <nav class="topnav" role="navigation" aria-label="Menú principal">
        <div class="topnav-left">
            <span class="titulo">⚙️ Panel Admin</span>
            <span class="sub">| Control total del sistema</span>
        </div>
        <div class="topnav-center" role="toolbar" aria-label="Opciones de accesibilidad">
            <button class="btn-access" id="btnContraste">🎨 Alto Contraste</button>
            <button class="btn-access" id="btnTexto">🔤 Texto Grande</button>
            <button class="btn-access" id="btnAudio">🔊 Música</button>
        </div>
        <div class="topnav-right">
            <a href="panelDocente.jsp" class="btn btn-success btn-sm">📊 Panel Docente</a>
            <a href="menuJuego.jsp"    class="btn btn-secondary btn-sm">🗺️ Ir al Mapa</a>
            <a href="LogoutServlet"    class="btn btn-danger btn-sm">🚪 Cerrar Sesión</a>
        </div>
    </nav>

    <!-- CONTENIDO -->
    <div class="main-content" role="main">
        <h1>⚙️ Gestión del Sistema</h1>

        <%
            Conexion conConfig = new Conexion();
            Connection cn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            try {
                cn = conConfig.getConnection();
        %>

        <!-- TABLA ESTUDIANTES -->
        <div class="table-container" role="region" aria-label="Gestión de estudiantes">
            <h2>👨‍🎓 Gestión de Estudiantes</h2>
            <table class="table table-hover">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nombre</th>
                        <th>Usuario</th>
                        <th>Estado</th>
                        <th>Acciones</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        ps = cn.prepareStatement(
                            "SELECT id_usuario, nombre, apellido, usuario, activo " +
                            "FROM usuarios WHERE id_rol = 2 ORDER BY nombre");
                        rs = ps.executeQuery();
                        while (rs.next()) {
                            boolean activo = rs.getBoolean("activo");
                            int idUser = rs.getInt("id_usuario");
                    %>
                    <tr>
                        <td><%= idUser %></td>
                        <td><strong><%= rs.getString("nombre") %> <%= rs.getString("apellido") %></strong></td>
                        <td><%= rs.getString("usuario") %></td>
                        <td>
                            <span class="badge <%= activo ? "bg-success" : "bg-danger" %>">
                                <%= activo ? "✅ Activo" : "🔒 Bloqueado" %>
                            </span>
                        </td>
                        <td>
                            <a href="GestionUsuarioServlet?accion=<%= activo ? "bloquear" : "activar" %>&id=<%= idUser %>"
                               class="btn btn-sm <%= activo ? "btn-danger" : "btn-success" %>">
                               <%= activo ? "🔒 Bloquear" : "✅ Activar" %>
                            </a>
                        </td>
                    </tr>
                    <%
                        }
                        rs.close(); ps.close();
                    %>
                </tbody>
            </table>
        </div>

        <!-- BITÁCORA -->
        <div class="table-container" role="region" aria-label="Bitácora de eventos">
            <h2>📋 Bitácora de Eventos</h2>
            <div style="max-height:320px; overflow-y:auto;" tabindex="0">
                <table class="table table-sm">
                    <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Usuario</th>
                            <th>Acción</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            ps = cn.prepareStatement(
                                "SELECT b.id_bitacora, b.id_usuario, b.accion, b.fecha_accion, " +
                                "u.nombre, u.apellido FROM bitacora b " +
                                "LEFT JOIN usuarios u ON b.id_usuario = u.id_usuario " +
                                "ORDER BY b.id_bitacora DESC LIMIT 50");
                            rs = ps.executeQuery();
                            while (rs.next()) {
                        %>
                        <tr>
                            <td style="font-size:0.8rem; white-space:nowrap;">
                                <%= rs.getTimestamp("fecha_accion") != null ?
                                    rs.getTimestamp("fecha_accion").toString().substring(0,16) : "-" %>
                            </td>
                            <td>
                                <% if (rs.getString("nombre") != null) { %>
                                    <%= rs.getString("nombre") %> <%= rs.getString("apellido") %>
                                <% } else { %>
                                    ID: <%= rs.getInt("id_usuario") %>
                                <% } %>
                            </td>
                            <td style="font-size:0.85rem;"><%= rs.getString("accion") %></td>
                        </tr>
                        <%
                            }
                        } catch (Exception e) {
                            System.err.println("Error adminGestion: " + e.getMessage());
                        } finally {
                            try { if(rs!=null) rs.close(); if(ps!=null) ps.close(); if(cn!=null) cn.close(); }
                            catch (Exception e) { e.printStackTrace(); }
                        }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script>
        const audio = document.getElementById('audioAmbiente');
        let audioActivo = false;
        function toggleAudio(b1, b2) {
            if (!audioActivo) { audio.play(); b1.textContent='🔇 Silenciar'; if(b2) b2.textContent='🔇 Silenciar'; audioActivo=true; }
            else { audio.pause(); b1.textContent='🔊 Música'; if(b2) b2.textContent='🔊 Música'; audioActivo=false; }
        }
        const b1 = document.getElementById('btnAudio');
        const b2 = document.getElementById('btnAudio2');
        b1.addEventListener('click', () => toggleAudio(b1, b2));
        b2.addEventListener('click', () => toggleAudio(b2, b1));
        document.getElementById('btnContraste').addEventListener('click', () => {
            document.body.classList.toggle('high-contrast');
            document.getElementById('btnContraste').textContent =
                document.body.classList.contains('high-contrast') ? '🎨 Normal' : '🎨 Alto Contraste';
        });
        document.getElementById('btnTexto').addEventListener('click', () => {
            document.body.classList.toggle('text-large');
            document.getElementById('btnTexto').textContent =
                document.body.classList.contains('text-large') ? '🔤 Normal' : '🔤 Texto Grande';
        });
    </script>
</body>
</html>