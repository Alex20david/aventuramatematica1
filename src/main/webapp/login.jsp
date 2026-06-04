<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("idUsuario") != null) {
        String rol = (String) session.getAttribute("rolUsuario");
        if ("DOCENTE".equalsIgnoreCase(rol) || "ADMIN".equalsIgnoreCase(rol)) {
            response.sendRedirect("panelDocente.jsp");
        } else {
            response.sendRedirect("menuJuego.jsp");
        }
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Aventura Matemática - Iniciar Sesión</title>
    <link rel="stylesheet" href="recursos/css/login.css">
</head>
<body>

    <!-- AUDIO AMBIENTE (en todos los JSP menos juego.jsp) -->
    <audio id="audioAmbiente" loop>
        <source src="recursos/multimedia/ambiente.mpeg" type="audio/mpeg">
    </audio>

    <!-- ACCESIBILIDAD 1: Barra de accesibilidad -->
    <div class="accessibility-bar" role="toolbar" aria-label="Opciones de accesibilidad">
        <button class="btn-access" id="btnContraste" 
                aria-label="Activar modo alto contraste">
            🎨 Alto Contraste
        </button>
        <button class="btn-access" id="btnTexto" 
                aria-label="Aumentar tamaño del texto">
            🔤 Texto Grande
        </button>
        <button class="btn-access" id="btnAudio"
                aria-label="Activar música de fondo">
            🔊 Música
        </button>
    </div>

    <div class="login-container" role="main">
        <h1>⚔️ Aventura Matemática 🛡️</h1>
        <p class="subtitle">Supera los desafíos numéricos y sube de nivel</p>

        <!-- Mensaje registro exitoso -->
        <% if ("exitoso".equals(request.getParameter("registro"))) { %>
            <div class="success-msg" role="alert">
                ✅ ¡Registro exitoso! Ya puedes iniciar sesión.
            </div>
        <% } %>

        <!-- Mensaje error -->
        <% if (request.getAttribute("error") != null) { %>
            <div class="error-msg" role="alert">
                <%= request.getAttribute("error") %>
            </div>
        <% } %>

        <!-- Mensaje sesión cerrada -->
        <% if ("sesion_cerrada".equals(request.getParameter("msg"))) { %>
            <div class="success-msg" role="alert">
                👋 Sesión cerrada correctamente.
            </div>
        <% } %>

        <!-- ACCESIBILIDAD 2: Labels y aria en el formulario -->
        <form action="LoginServlet" method="POST" aria-label="Formulario de inicio de sesión">
            <div class="form-group">
                <label for="txtUsuario">USUARIO / CORREO</label>
                <input type="text" 
                       id="txtUsuario" 
                       name="txtUsuario" 
                       placeholder="Ej: estudiante@mail.com" 
                       required 
                       autocomplete="off"
                       aria-required="true"
                       aria-label="Campo de usuario o correo electrónico">
            </div>
            <div class="form-group">
                <label for="txtClave">CONTRASEÑA</label>
                <input type="password" 
                       id="txtClave" 
                       name="txtClave" 
                       placeholder="••••••••" 
                       required
                       aria-required="true"
                       aria-label="Campo de contraseña">
            </div>
            <button type="submit" 
                    class="btn-login"
                    aria-label="Iniciar sesión en el juego">
                ¡INGRESAR AL JUEGO!
            </button>
        </form>

        <div style="margin-top: 15px; text-align: center;">
            <p>¿No tienes cuenta? 
                <a href="registro.jsp" 
                   style="color:#fff; text-decoration:underline;"
                   aria-label="Ir a la página de registro">
                   Regístrate aquí
                </a>
            </p>
        </div>
    </div>

    <script>
        // Audio ambiente
        const audio = document.getElementById('audioAmbiente');
        const btnAudio = document.getElementById('btnAudio');
        let audioActivo = false;

        btnAudio.addEventListener('click', () => {
            if (!audioActivo) {
                audio.play();
                btnAudio.textContent = '🔇 Silenciar';
                btnAudio.setAttribute('aria-label', 'Silenciar música de fondo');
                audioActivo = true;
            } else {
                audio.pause();
                btnAudio.textContent = '🔊 Música';
                btnAudio.setAttribute('aria-label', 'Activar música de fondo');
                audioActivo = false;
            }
        });

        // Alto contraste
        document.getElementById('btnContraste').addEventListener('click', () => {
            document.body.classList.toggle('high-contrast');
            const activo = document.body.classList.contains('high-contrast');
            document.getElementById('btnContraste').textContent = activo ? '🎨 Contraste Normal' : '🎨 Alto Contraste';
        });

        // Texto grande
        document.getElementById('btnTexto').addEventListener('click', () => {
            document.body.classList.toggle('text-large');
            const activo = document.body.classList.contains('text-large');
            document.getElementById('btnTexto').textContent = activo ? '🔤 Texto Normal' : '🔤 Texto Grande';
        });
    </script>

</body>
</html>