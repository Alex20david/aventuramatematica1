<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Aventura Matemática | Inicio</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Cinzel:wght@400;700;900&family=Orbitron:wght@400;700&display=swap');

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Orbitron', sans-serif;
            background: #000;
            color: #fff;
            overflow-x: hidden;
        }

        /* ===== HERO SECTION ===== */
        .hero-section {
            position: relative;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            overflow: hidden;
        }

        .background-stage {
            position: absolute; top: 0; left: 0;
            width: 100%; height: 100%;
            background: linear-gradient(rgba(0,0,0,0.75), rgba(0,0,0,0.75)),
                        url('recursos/multimedia/fondo_escena.jpg') center/cover;
            filter: blur(4px) brightness(0.6);
            transform: scale(1.05);
        }

        .hero-content {
            position: relative; z-index: 2;
            text-align: center;
            width: 80%; max-width: 750px;
            padding: 50px;
            background: rgba(10,10,15,0.85);
            border: 1px solid #f1c40f;
            border-radius: 20px;
            box-shadow: 0 0 50px rgba(241,196,15,0.2);
        }

        .hero-content h1 {
            font-family: 'Cinzel', serif;
            color: #f1c40f;
            font-size: 3rem;
            text-transform: uppercase;
            margin-bottom: 10px;
        }

        .tagline {
            color: #e67e22;
            letter-spacing: 5px;
            margin-bottom: 15px;
            font-size: 1rem;
        }

        .divider { width: 100px; height: 2px; background: #f1c40f; margin: 20px auto; }

        .hero-desc {
            color: #ddd;
            font-size: 1rem;
            line-height: 1.8;
            margin-bottom: 30px;
            font-family: 'Segoe UI', sans-serif;
        }

        .btn-group-hero {
            display: flex;
            gap: 20px;
            justify-content: center;
            flex-wrap: wrap;
            margin-top: 10px;
        }

        .btn-hero {
            padding: 15px 40px;
            font-size: 1rem;
            font-weight: 900;
            text-transform: uppercase;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            text-decoration: none;
            transition: all 0.3s ease;
            font-family: 'Orbitron', sans-serif;
        }

        .btn-primary-hero {
            background: #f1c40f;
            color: #000;
            box-shadow: 0 0 15px #f1c40f;
        }
        .btn-primary-hero:hover {
            transform: scale(1.05);
            background: #fff;
            box-shadow: 0 0 30px #fff;
        }

        .btn-secondary-hero {
            background: transparent;
            color: #f1c40f;
            border: 2px solid #f1c40f;
        }
        .btn-secondary-hero:hover {
            background: rgba(241,196,15,0.1);
            transform: scale(1.05);
        }

        .btn-hero:focus { outline: 3px solid #fff; outline-offset: 4px; }

        .scroll-hint {
            position: absolute;
            bottom: 30px; left: 50%;
            transform: translateX(-50%);
            z-index: 2;
            color: #f1c40f;
            font-size: 0.75rem;
            letter-spacing: 3px;
            animation: bounce 2s infinite;
        }

        @keyframes bounce {
            0%, 100% { transform: translateX(-50%) translateY(0); }
            50%       { transform: translateX(-50%) translateY(-10px); }
        }

        /* ===== ODS SECTION ===== */
        .ods-section {
            background: linear-gradient(135deg, #1a0a3e 0%, #0a1628 100%);
            padding: 80px 40px;
            text-align: center;
            border-top: 2px solid #f1c40f;
        }

        .ods-badge {
            display: inline-block;
            background: #c0392b;
            color: #fff;
            padding: 8px 20px;
            border-radius: 30px;
            font-size: 0.8rem;
            letter-spacing: 3px;
            text-transform: uppercase;
            margin-bottom: 20px;
            font-family: 'Segoe UI', sans-serif;
        }

        .ods-section h2 {
            font-family: 'Cinzel', serif;
            color: #f1c40f;
            font-size: 2rem;
            margin-bottom: 20px;
        }

        .ods-section p {
            color: #ccc;
            font-size: 1rem;
            max-width: 700px;
            margin: 0 auto 40px;
            line-height: 1.8;
            font-family: 'Segoe UI', sans-serif;
        }

        .ods-stats {
            display: flex;
            justify-content: center;
            gap: 40px;
            flex-wrap: wrap;
            margin-top: 30px;
        }

        .ods-stat-box {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(241,196,15,0.3);
            border-radius: 15px;
            padding: 25px 35px;
            min-width: 200px;
        }

        .ods-stat-num {
            font-size: 2.5rem;
            font-weight: bold;
            color: #f1c40f;
        }

        .ods-stat-label {
            font-size: 0.8rem;
            color: #aaa;
            margin-top: 5px;
            font-family: 'Segoe UI', sans-serif;
        }

        /* ===== OPERACIONES SECTION ===== */
        .ops-section {
            background: linear-gradient(135deg, #0f171e 0%, #1a0a3e 100%);
            padding: 80px 40px;
            text-align: center;
            border-top: 1px solid rgba(255,255,255,0.1);
        }

        .ops-section h2 {
            font-family: 'Cinzel', serif;
            color: #f1c40f;
            font-size: 2rem;
            margin-bottom: 10px;
        }

        .ops-section .subtitle {
            color: #aaa;
            font-size: 0.85rem;
            letter-spacing: 3px;
            margin-bottom: 50px;
            font-family: 'Segoe UI', sans-serif;
        }

        .ops-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 30px;
            max-width: 1000px;
            margin: 0 auto;
        }

        .op-card {
            background: rgba(255,255,255,0.03);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 15px;
            padding: 30px;
            transition: all 0.3s ease;
            text-align: left;
        }

        .op-card:hover {
            transform: translateY(-5px);
            background: rgba(255,255,255,0.07);
        }

        .op-card.suma:hover  { border-color: #2ecc71; box-shadow: 0 0 20px rgba(46,204,113,0.3); }
        .op-card.resta:hover { border-color: #e74c3c; box-shadow: 0 0 20px rgba(231,76,60,0.3); }
        .op-card.multi:hover { border-color: #f1c40f; box-shadow: 0 0 20px rgba(241,196,15,0.3); }

        .op-icon {
            font-size: 3rem;
            margin-bottom: 15px;
            display: block;
        }

        .op-card h3 {
            font-family: 'Cinzel', serif;
            font-size: 1.3rem;
            margin-bottom: 10px;
        }

        .op-card.suma  h3 { color: #2ecc71; }
        .op-card.resta h3 { color: #e74c3c; }
        .op-card.multi h3 { color: #f1c40f; }

        .op-card p {
            color: #bbb;
            font-size: 0.9rem;
            line-height: 1.7;
            font-family: 'Segoe UI', sans-serif;
            margin-bottom: 15px;
        }

        .op-ejemplo {
            background: rgba(0,0,0,0.4);
            border-radius: 10px;
            padding: 15px;
            text-align: center;
            font-size: 1.8rem;
            font-weight: bold;
            letter-spacing: 3px;
        }

        .op-card.suma  .op-ejemplo { color: #2ecc71; border: 1px solid #2ecc71; }
        .op-card.resta .op-ejemplo { color: #e74c3c; border: 1px solid #e74c3c; }
        .op-card.multi .op-ejemplo { color: #f1c40f; border: 1px solid #f1c40f; }

        /* ===== CTA SECTION ===== */
        .cta-section {
            background: linear-gradient(135deg, #1a0a3e 0%, #0f171e 100%);
            padding: 80px 40px;
            text-align: center;
            border-top: 2px solid rgba(241,196,15,0.3);
        }

        .cta-section h2 {
            font-family: 'Cinzel', serif;
            color: #f1c40f;
            font-size: 2rem;
            margin-bottom: 15px;
        }

        .cta-section p {
            color: #ccc;
            font-size: 1rem;
            margin-bottom: 30px;
            font-family: 'Segoe UI', sans-serif;
        }

        /* ===== ACCESIBILIDAD ===== */
        .accessibility-bar {
            position: fixed;
            top: 0; width: 100%;
            background: rgba(0,0,0,0.9);
            padding: 8px;
            text-align: center;
            z-index: 100;
            display: flex;
            justify-content: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .btn-access {
            background: #f1c40f;
            color: #000;
            border: none;
            padding: 6px 14px;
            border-radius: 5px;
            font-weight: bold;
            cursor: pointer;
            font-size: 0.75rem;
            transition: 0.2s;
        }
        .btn-access:hover { background: #fff; }
        .btn-access:focus { outline: 3px solid #fff; outline-offset: 2px; }

        body.high-contrast { background: #000 !important; }
        body.high-contrast .hero-content,
        body.high-contrast .op-card,
        body.high-contrast .ods-stat-box {
            background: #ffff00 !important;
            color: #000 !important;
            border-color: #000 !important;
        }
        body.high-contrast h1,
        body.high-contrast h2,
        body.high-contrast h3 { color: #000 !important; }
        body.high-contrast p   { color: #000 !important; }

        body.text-large p    { font-size: 1.2rem !important; }
        body.text-large h2   { font-size: 2.5rem !important; }

        /* Audio */
        .audio-control {
            position: fixed;
            bottom: 20px; right: 20px;
            z-index: 100;
        }
        .audio-control button {
            background: rgba(241,196,15,0.2);
            color: #f1c40f;
            border: 1px solid #f1c40f;
            padding: 8px 16px;
            border-radius: 20px;
            cursor: pointer;
            font-size: 0.85rem;
            transition: 0.2s;
        }
        .audio-control button:hover { background: rgba(241,196,15,0.4); }
        .audio-control button:focus { outline: 3px solid #fff; }

        body { padding-top: 42px; }
    </style>
</head>
<body>

    <!-- AUDIO AMBIENTE -->
    <audio id="audioAmbiente" loop>
        <source src="recursos/multimedia/ambiente.mpeg" type="audio/mpeg">
    </audio>

    <!-- ACCESIBILIDAD 1: Barra superior -->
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

    <!-- AUDIO FLOTANTE -->
    <div class="audio-control">
        <button id="btnAudio2" aria-label="Controlar música">🔊 Música</button>
    </div>

    <!-- ===== HERO ===== -->
    <section class="hero-section" aria-label="Pantalla principal">
        <div class="background-stage" role="presentation"></div>
        <div class="hero-content" role="main">
            <h1 aria-label="La Amenaza de Leocetus - Aventura Matemática">
                ⚔️ LA AMENAZA DE LEOCETUS
            </h1>
            <div class="tagline">EL DESAFÍO DEFINITIVO HA COMENZADO</div>
            <div class="divider" role="separator"></div>
            <p class="hero-desc">
                El guardián de las islas flotantes ha corrompido el tejido numérico.
                Tu conocimiento matemático es la única llave para restaurar el equilibrio.
                Aprende, practica y derrota a Leocetus.
            </p>
            <div class="btn-group-hero">
                <a href="login.jsp"
                   class="btn-hero btn-primary-hero"
                   aria-label="Iniciar sesión en el juego">
                   ⚔️ Iniciar Sesión
                </a>
                <a href="login.jsp?redirect=clases"
                   class="btn-hero btn-secondary-hero"
                   aria-label="Ver clases de matemáticas, requiere registro">
                   📚 Ver Clases
                </a>
            </div>
        </div>
        <div class="scroll-hint" aria-hidden="true">▼ DESCUBRE MÁS ▼</div>
    </section>

    <!-- ===== ODS 4 ===== -->
    <section class="ods-section" aria-label="Objetivo de Desarrollo Sostenible 4">
        <div class="ods-badge" aria-label="ODS 4 Educación de Calidad">
            🌍 ODS 4 — Educación de Calidad
        </div>
        <h2>¿Por qué aprender Matemáticas?</h2>
        <p>
            La educación de calidad es un derecho fundamental. Las matemáticas son la base
            del pensamiento lógico, la resolución de problemas y el desarrollo científico.
            Aventura Matemática nace para hacer este aprendizaje accesible, divertido y efectivo
            para todos los niños y jóvenes.
        </p>
        <div class="ods-stats" role="region" aria-label="Estadísticas educativas globales">
            <div class="ods-stat-box">
                <div class="ods-stat-num">617M</div>
                <div class="ods-stat-label">Niños sin competencias básicas en matemáticas</div>
            </div>
            <div class="ods-stat-box">
                <div class="ods-stat-num">4to</div>
                <div class="ods-stat-label">ODS de la ONU: Educación de Calidad</div>
            </div>
            <div class="ods-stat-box">
                <div class="ods-stat-num">3</div>
                <div class="ods-stat-label">Operaciones matemáticas que dominarás</div>
            </div>
        </div>
    </section>

    <!-- ===== OPERACIONES ===== -->
    <section class="ops-section" aria-label="Operaciones matemáticas del juego">
        <h2>Las Operaciones del Desafío</h2>
        <p class="subtitle">APRENDE · PRACTICA · DOMINA</p>

        <div class="ops-grid">
            <!-- SUMA -->
            <div class="op-card suma" role="article" aria-label="Operación suma">
                <span class="op-icon" aria-hidden="true">➕</span>
                <h3>La Suma</h3>
                <p>
                    La suma es la operación matemática que combina dos o más números
                    para obtener un total. Es la primera habilidad que dominarás
                    en las Praderas de Leocetus.
                </p>
                <div class="op-ejemplo" aria-label="Ejemplo de suma: 15 más 8 igual a 23">
                    15 + 8 = 23
                </div>
            </div>

            <!-- RESTA -->
            <div class="op-card resta" role="article" aria-label="Operación resta">
                <span class="op-icon" aria-hidden="true">➖</span>
                <h3>La Resta</h3>
                <p>
                    La resta permite encontrar la diferencia entre dos números.
                    Se desbloquea al dominar las sumas y te abre el Valle
                    de los Desafíos numéricos.
                </p>
                <div class="op-ejemplo" aria-label="Ejemplo de resta: 20 menos 7 igual a 13">
                    20 - 7 = 13
                </div>
            </div>

            <!-- MULTIPLICACIÓN -->
            <div class="op-card multi" role="article" aria-label="Operación multiplicación">
                <span class="op-icon" aria-hidden="true">✖️</span>
                <h3>La Multiplicación</h3>
                <p>
                    La multiplicación es una suma repetida de forma eficiente.
                    El desafío más poderoso, reservado para los héroes que
                    dominaron las operaciones anteriores.
                </p>
                <div class="op-ejemplo" aria-label="Ejemplo de multiplicación: 6 por 4 igual a 24">
                    6 × 4 = 24
                </div>
            </div>
        </div>
    </section>
    <!-- ===== FOOTER ===== -->
<footer style="
    background: #0a0a0f;
    border-top: 1px solid rgba(241,196,15,0.3);
    padding: 30px 40px;
    text-align: center;
    font-family: 'Segoe UI', sans-serif;
">
    <div style="margin-bottom: 10px;">
        <span style="color: #aaa; font-size: 0.9rem;">
            Desarrollado por
        </span>
        <span style="color: #f1c40f; font-weight: bold; font-size: 0.95rem; margin-left: 6px;">
            Alex Chacha
        </span>
        <span style="color: #aaa; font-size: 0.9rem; margin-left: 6px;">
            — Universidad Politécnica Salesiana
        </span>
    </div>
    <div>
        <a href="https://github.com/Alex20david"
           target="_blank"
           rel="noopener noreferrer"
           aria-label="GitHub de Alex Chacha"
           style="
               display: inline-flex;
               align-items: center;
               gap: 8px;
               color: #f1c40f;
               text-decoration: none;
               font-size: 0.9rem;
               border: 1px solid rgba(241,196,15,0.4);
               padding: 8px 20px;
               border-radius: 20px;
               transition: all 0.3s;
           "
           onmouseover="this.style.background='rgba(241,196,15,0.1)'"
           onmouseout="this.style.background='transparent'">
            <svg height="20" width="20" viewBox="0 0 16 16" fill="#f1c40f"
                 aria-hidden="true">
                <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38
                         0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13
                         -.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66
                         .07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15
                         -.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27
                         .68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12
                         .51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48
                         0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.013 8.013 0 0016 8c0-4.42-3.58-8-8-8z"/>
            </svg>
            github.com/Alex20david
        </a>
    </div>
    <div style="margin-top: 12px; color: #555; font-size: 0.8rem;">
        © 2026 Aventura Matemática — ODS 4 Educación de Calidad
    </div>
</footer>



    <script>
        const audio = document.getElementById('audioAmbiente');
        let audioActivo = false;

        function toggleAudio(btn) {
            if (!audioActivo) {
                audio.play();
                btn.textContent = '🔇 Silenciar';
                audioActivo = true;
            } else {
                audio.pause();
                btn.textContent = '🔊 Música';
                audioActivo = false;
            }
        }

        document.getElementById('btnAudio').addEventListener('click', () => {
            toggleAudio(document.getElementById('btnAudio'));
            document.getElementById('btnAudio2').textContent = audioActivo ? '🔇 Silenciar' : '🔊 Música';
        });

        document.getElementById('btnAudio2').addEventListener('click', () => {
            toggleAudio(document.getElementById('btnAudio2'));
            document.getElementById('btnAudio').textContent = audioActivo ? '🔇 Silenciar' : '🔊 Música';
        });

        document.getElementById('btnContraste').addEventListener('click', () => {
            document.body.classList.toggle('high-contrast');
            const activo = document.body.classList.contains('high-contrast');
            document.getElementById('btnContraste').textContent = activo ? '🎨 Normal' : '🎨 Alto Contraste';
        });

        document.getElementById('btnTexto').addEventListener('click', () => {
            document.body.classList.toggle('text-large');
            const activo = document.body.classList.contains('text-large');
            document.getElementById('btnTexto').textContent = activo ? '🔤 Normal' : '🔤 Texto Grande';
        });
    </script>

</body>
</html>