<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registro - Aventura Matemática</title>
    <link rel="stylesheet" href="recursos/css/login.css">
    <style>
        .login-container { margin-top: 60px; }
        input[type="email"] {
            width: 100%;
            padding: 12px;
            border: none;
            border-radius: 8px;
            background: rgba(255,255,255,0.2);
            color: #fff;
            font-size: 1rem;
            outline: none;
            transition: 0.3s ease;
        }
        input[type="email"]:focus {
            background: rgba(255,255,255,0.3);
            box-shadow: 0 0 10px #00f2fe;
            outline: 3px solid #00f2fe;
        }
    </style>
</head>
<body>

    <!-- AUDIO AMBIENTE -->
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
        <h1>📝 Registro</h1>
        <p class="subtitle">Crea tu cuenta y únete a la aventura</p>

        <!-- Mensaje de error -->
        <% if ("true".equals(request.getParameter("error"))) { %>
            <div class="error-msg" role="alert">
                ❌ Error al registrarse. El correo ya puede estar en uso.
            </div>
        <% } %>

        <!-- ACCESIBILIDAD 2: aria en formulario -->
        <form action="RegistroServlet" method="POST" 
              aria-label="Formulario de registro de estudiante">
            <div class="form-group">
                <label for="txtNombre">NOMBRE</label>
                <input type="text"
                       id="txtNombre"
                       name="txtNombre"
                       placeholder="Ej: Juan"
                       required
                       aria-required="true"
                       aria-label="Campo de nombre">
            </div>
            <div class="form-group">
                <label for="txtApellido">APELLIDO</label>
                <input type="text"
                       id="txtApellido"
                       name="txtApellido"
                       placeholder="Ej: Pérez"
                       required
                       aria-required="true"
                       aria-label="Campo de apellido">
            </div>
            <div class="form-group">
                <label for="txtEmail">CORREO ELECTRÓNICO</label>
                <input type="email"
                       id="txtEmail"
                       name="txtEmail"
                       placeholder="Ej: juan@mail.com"
                       required
                       aria-required="true"
                       aria-label="Campo de correo electrónico">
            </div>
            <div class="form-group">
                <label for="txtClave">CONTRASEÑA</label>
                <input type="password"
                       id="txtClave"
                       name="txtClave"
                       placeholder="Mínimo 8 caracteres"
                       pattern=".{8,}"
                       title="La clave debe tener al menos 8 caracteres"
                       required
                       aria-required="true"
                       aria-label="Campo de contraseña, mínimo 8 caracteres">
            </div>
            <button type="submit"
                    class="btn-login"
                    aria-label="Crear cuenta de estudiante">
                CREAR CUENTA
            </button>
        </form>

        <div style="margin-top: 15px; text-align: center;">
            <p>¿Ya tienes cuenta?
                <a href="login.jsp"
                   style="color:#fff; text-decoration:underline;"
                   aria-label="Volver al inicio de sesión">
                   Inicia sesión aquí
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