<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    HttpSession sesion = request.getSession(false);
    if (sesion == null || sesion.getAttribute("idUsuario") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String nombreUsuario = (String) sesion.getAttribute("nombreUsuario");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Aventura Matemática | Clases</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Cinzel:wght@400;700;900&family=Orbitron:wght@400;700&display=swap');

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #0f171e 0%, #1a0a3e 100%);
            color: #fff;
            min-height: 100vh;
            padding-top: 50px;
            padding-bottom: 100px;
        }

        /* ── ACCESIBILIDAD ── */
        .accessibility-bar {
            position: fixed; top: 0; left: 0;
            width: 100%; background: rgba(0,0,0,0.9);
            padding: 8px; text-align: center; z-index: 200;
            display: flex; justify-content: center; gap: 10px; flex-wrap: wrap;
        }
        .btn-access {
            background: #f1c40f; color: #000; border: none;
            padding: 6px 14px; border-radius: 5px; font-weight: bold;
            cursor: pointer; font-size: 0.75rem; transition: 0.2s;
            font-family: 'Orbitron', sans-serif;
        }
        .btn-access:hover { background: #fff; }
        .btn-access:focus { outline: 3px solid #fff; outline-offset: 2px; }

        body.high-contrast { background: #000 !important; }
        body.high-contrast .clase-card  { background: #111 !important; border-color: #ffff00 !important; }
        body.high-contrast h1, body.high-contrast h2,
        body.high-contrast h3           { color: #ffff00 !important; }
        body.high-contrast p            { color: #ffff00 !important; }
        body.high-contrast .teoria-item { background: #111 !important; border-color: #ffff00 !important; }

        body.text-large p    { font-size: 1.15rem !important; }
        body.text-large h2   { font-size: 2.2rem !important; }
        body.text-large h3   { font-size: 1.6rem !important; }

        /* ── HEADER ── */
        .page-header {
            text-align: center;
            padding: 40px 20px 20px;
        }
        .page-header .badge {
            display: inline-block;
            background: rgba(241,196,15,0.15);
            border: 1px solid #f1c40f;
            color: #f1c40f;
            padding: 6px 20px; border-radius: 30px;
            font-size: 0.75rem; letter-spacing: 3px;
            text-transform: uppercase; margin-bottom: 15px;
            font-family: 'Orbitron', sans-serif;
        }
        .page-header h1 {
            font-family: 'Cinzel', serif;
            color: #f1c40f; font-size: 2.5rem;
            margin-bottom: 8px;
        }
        .page-header p {
            color: #aaa; font-size: 1rem; letter-spacing: 1px;
        }
        .divider {
            width: 80px; height: 2px;
            background: #f1c40f; margin: 20px auto 0;
        }

        /* ── NAVEGACIÓN DE SECCIONES ── */
        .nav-clases {
            display: flex; justify-content: center;
            gap: 12px; flex-wrap: wrap;
            padding: 30px 20px 10px;
        }
        .nav-btn {
            padding: 10px 24px;
            border-radius: 30px; border: 2px solid;
            font-weight: bold; cursor: pointer;
            font-size: 0.85rem; transition: all 0.3s;
            text-decoration: none; font-family: 'Orbitron', sans-serif;
            background: transparent;
        }
        .nav-btn.suma  { border-color: #2ecc71; color: #2ecc71; }
        .nav-btn.resta { border-color: #e74c3c; color: #e74c3c; }
        .nav-btn.multi { border-color: #f1c40f; color: #f1c40f; }
        .nav-btn.suma:hover  { background: #2ecc71; color: #000; }
        .nav-btn.resta:hover { background: #e74c3c; color: #fff; }
        .nav-btn.multi:hover { background: #f1c40f; color: #000; }
        .nav-btn:focus { outline: 3px solid #fff; outline-offset: 3px; }

        /* ── TARJETAS DE CLASE ── */
        .clases-container {
            max-width: 900px; margin: 0 auto; padding: 20px;
            display: flex; flex-direction: column; gap: 60px;
        }

        .clase-card {
            background: rgba(255,255,255,0.03);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 20px;
            overflow: hidden;
            transition: box-shadow 0.3s;
        }
        .clase-card.suma  { border-top: 4px solid #2ecc71; }
        .clase-card.resta { border-top: 4px solid #e74c3c; }
        .clase-card.multi { border-top: 4px solid #f1c40f; }

        .clase-card:hover { box-shadow: 0 0 30px rgba(241,196,15,0.1); }

        /* Encabezado de la carta */
        .clase-header {
            padding: 25px 30px;
            display: flex; align-items: center; gap: 15px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .clase-icon { font-size: 2.5rem; }
        .clase-header h2 {
            font-family: 'Cinzel', serif; font-size: 1.6rem;
        }
        .clase-card.suma  .clase-header h2 { color: #2ecc71; }
        .clase-card.resta .clase-header h2 { color: #e74c3c; }
        .clase-card.multi .clase-header h2 { color: #f1c40f; }
        .clase-header p { color: #aaa; font-size: 0.9rem; margin-top: 4px; }

        /* Cuerpo de la carta */
        .clase-body { padding: 30px; }

        /* Video */
        .video-wrapper {
            position: relative; padding-bottom: 56.25%;
            height: 0; overflow: hidden;
            border-radius: 12px; margin-bottom: 30px;
            border: 1px solid rgba(255,255,255,0.1);
        }
        .video-wrapper iframe {
            position: absolute; top: 0; left: 0;
            width: 100%; height: 100%; border: none;
        }

        /* Teoría */
        .teoria-titulo {
            font-family: 'Cinzel', serif; font-size: 1.1rem;
            color: #f1c40f; margin-bottom: 15px;
            display: flex; align-items: center; gap: 8px;
        }
        .teoria-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 15px; margin-bottom: 20px;
        }
        .teoria-item {
            background: rgba(0,0,0,0.3);
            border-radius: 10px; padding: 16px;
            border-left: 3px solid;
        }
        .clase-card.suma  .teoria-item { border-color: #2ecc71; }
        .clase-card.resta .teoria-item { border-color: #e74c3c; }
        .clase-card.multi .teoria-item { border-color: #f1c40f; }

        .teoria-item h4 {
            font-size: 0.85rem; color: #fff;
            margin-bottom: 6px; font-family: 'Orbitron', sans-serif;
        }
        .teoria-item p { color: #bbb; font-size: 0.88rem; line-height: 1.6; }

        /* Ejemplo visual */
        .ejemplo-box {
            background: rgba(0,0,0,0.4);
            border-radius: 12px; padding: 20px;
            text-align: center; margin-top: 10px;
        }
        .ejemplo-operacion {
            font-size: 2.5rem; font-weight: bold;
            letter-spacing: 4px; margin-bottom: 8px;
            font-family: 'Orbitron', sans-serif;
        }
        .clase-card.suma  .ejemplo-operacion { color: #2ecc71; }
        .clase-card.resta .ejemplo-operacion { color: #e74c3c; }
        .clase-card.multi .ejemplo-operacion { color: #f1c40f; }
        .ejemplo-box p { color: #aaa; font-size: 0.85rem; }

        /* ── BOTÓN FLOTANTE PRACTICAR ── */
        .btn-practicar {
            position: fixed; bottom: 25px; right: 25px;
            background: #f1c40f; color: #000;
            border: none; padding: 15px 28px;
            border-radius: 50px; font-weight: 900;
            font-size: 1rem; cursor: pointer;
            text-decoration: none;
            box-shadow: 0 0 25px rgba(241,196,15,0.5);
            transition: all 0.3s; z-index: 150;
            font-family: 'Orbitron', sans-serif;
            animation: pulso 2s infinite;
        }
        .btn-practicar:hover {
            transform: scale(1.08);
            box-shadow: 0 0 40px rgba(241,196,15,0.8);
            animation: none;
        }
        .btn-practicar:focus { outline: 3px solid #fff; outline-offset: 3px; }

        @keyframes pulso {
            0%, 100% { box-shadow: 0 0 25px rgba(241,196,15,0.5); }
            50%       { box-shadow: 0 0 45px rgba(241,196,15,0.9); }
        }

        /* ── AUDIO FLOTANTE ── */
        .audio-control {
            position: fixed; bottom: 25px; left: 25px; z-index: 150;
        }
        .audio-control button {
            background: rgba(241,196,15,0.15); color: #f1c40f;
            border: 1px solid #f1c40f; padding: 10px 18px;
            border-radius: 25px; cursor: pointer; font-size: 0.85rem;
            transition: 0.2s;
        }
        .audio-control button:hover { background: rgba(241,196,15,0.35); }
        .audio-control button:focus { outline: 3px solid #fff; }
    </style>
</head>
<body>

    <audio id="audioAmbiente" loop>
        <source src="recursos/multimedia/ambiente.mpeg" type="audio/mpeg">
    </audio>

    <!-- ACCESIBILIDAD -->
    <div class="accessibility-bar" role="toolbar" aria-label="Opciones de accesibilidad">
        <button class="btn-access" id="btnContraste" aria-label="Activar modo alto contraste">🎨 Alto Contraste</button>
        <button class="btn-access" id="btnTexto"    aria-label="Aumentar tamaño del texto">🔤 Texto Grande</button>
    </div>

    <!-- HEADER -->
    <div class="page-header">
        <div class="badge">📚 Material de Estudio</div>
        <h1>⚔️ Clases del Héroe</h1>
        <p>Bienvenido, <strong style="color:#f1c40f;"><%= nombreUsuario %></strong> — domina la teoría antes de batallar</p>
        <div class="divider"></div>
    </div>

    <!-- NAVEGACIÓN RÁPIDA -->
    <nav class="nav-clases" aria-label="Ir a sección de operación">
        <a href="#sumas"          class="nav-btn suma"  aria-label="Ir a la clase de sumas">➕ Sumas</a>
        <a href="#restas"         class="nav-btn resta" aria-label="Ir a la clase de restas">➖ Restas</a>
        <a href="#multiplicacion" class="nav-btn multi" aria-label="Ir a la clase de multiplicación">✖️ Multiplicación</a>
    </nav>

    <div class="clases-container" role="main">

        <!-- ══════════════════════ SUMAS ══════════════════════ -->
        <article class="clase-card suma" id="sumas" aria-label="Clase de Sumas">
            <div class="clase-header">
                <span class="clase-icon" aria-hidden="true">➕</span>
                <div>
                    <h2>La Suma</h2>
                    <p>La operación más poderosa para comenzar tu aventura</p>
                </div>
            </div>
            <div class="clase-body">

                <!-- Video -->
                <div class="video-wrapper" aria-label="Video explicativo sobre la suma">
                    <iframe
                        src="https://www.youtube.com/embed/oexd_Dfic_Q"
                        title="Aprende a sumar - Video educativo"
                        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                        allowfullscreen>
                    </iframe>
                </div>

                <!-- Teoría -->
                <div class="teoria-titulo">📖 ¿Qué es la Suma?</div>
                <div class="teoria-grid">
                    <div class="teoria-item">
                        <h4>Definición</h4>
                        <p>La suma es la operación matemática que combina dos o más números (sumandos) para obtener un resultado llamado <strong>total</strong> o <strong>suma</strong>.</p>
                    </div>
                    <div class="teoria-item">
                        <h4>Propiedad Conmutativa</h4>
                        <p>El orden de los sumandos no altera el resultado. <br><strong>5 + 3 = 3 + 5 = 8</strong></p>
                    </div>
                    <div class="teoria-item">
                        <h4>Propiedad Asociativa</h4>
                        <p>Al sumar tres o más números, el agrupamiento no cambia el resultado. <br><strong>(2+3)+4 = 2+(3+4) = 9</strong></p>
                    </div>
                    <div class="teoria-item">
                        <h4>Elemento Neutro</h4>
                        <p>Cualquier número sumado con 0 da el mismo número. <br><strong>7 + 0 = 7</strong></p>
                    </div>
                </div>

                <div class="ejemplo-box" aria-label="Ejemplo visual de suma">
                    <div class="ejemplo-operacion">15 + 8 = 23</div>
                    <p>Sumando 15 manzanas y 8 manzanas obtienes 23 manzanas en total</p>
                </div>
            </div>
        </article>

        <!-- ══════════════════════ RESTAS ══════════════════════ -->
        <article class="clase-card resta" id="restas" aria-label="Clase de Restas">
            <div class="clase-header">
                <span class="clase-icon" aria-hidden="true">➖</span>
                <div>
                    <h2>La Resta</h2>
                    <p>Encuentra la diferencia y avanza por el Valle de los Desafíos</p>
                </div>
            </div>
            <div class="clase-body">

                <!-- Video -->
                <div class="video-wrapper" aria-label="Video explicativo sobre la resta">
                    <iframe
                        src="https://www.youtube.com/embed/dxBUiU0J9sg"
                        title="Aprende a restar - Video educativo"
                        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                        allowfullscreen>
                    </iframe>
                </div>

                <!-- Teoría -->
                <div class="teoria-titulo">📖 ¿Qué es la Resta?</div>
                <div class="teoria-grid">
                    <div class="teoria-item">
                        <h4>Definición</h4>
                        <p>La resta es la operación inversa a la suma. Se obtiene la <strong>diferencia</strong> entre el minuendo y el sustraendo.</p>
                    </div>
                    <div class="teoria-item">
                        <h4>Partes de la Resta</h4>
                        <p><strong>Minuendo</strong>: número del que se resta.<br><strong>Sustraendo</strong>: número que se resta.<br><strong>Diferencia</strong>: el resultado.</p>
                    </div>
                    <div class="teoria-item">
                        <h4>No es Conmutativa</h4>
                        <p>El orden SÍ importa en la resta. <br><strong>10 - 4 ≠ 4 - 10</strong></p>
                    </div>
                    <div class="teoria-item">
                        <h4>Verificación</h4>
                        <p>Puedes verificar una resta sumando la diferencia con el sustraendo.<br><strong>10 - 4 = 6 → 6 + 4 = 10 ✓</strong></p>
                    </div>
                </div>

                <div class="ejemplo-box" aria-label="Ejemplo visual de resta">
                    <div class="ejemplo-operacion">20 - 7 = 13</div>
                    <p>Si tenías 20 monedas y gastaste 7, te quedan 13 monedas</p>
                </div>
            </div>
        </article>

        <!-- ══════════════════════ MULTIPLICACIÓN ══════════════════════ -->
        <article class="clase-card multi" id="multiplicacion" aria-label="Clase de Multiplicación">
            <div class="clase-header">
                <span class="clase-icon" aria-hidden="true">✖️</span>
                <div>
                    <h2>La Multiplicación</h2>
                    <p>El poder definitivo de las Montañas de Leocetus</p>
                </div>
            </div>
            <div class="clase-body">

                <!-- Video -->
                <div class="video-wrapper" aria-label="Video explicativo sobre la multiplicación">
                    <iframe
                        src="https://www.youtube.com/embed/YFtEaVw5k1A"
                        title="Aprende a multiplicar - Video educativo"
                        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                        allowfullscreen>
                    </iframe>
                </div>

                <!-- Teoría -->
                <div class="teoria-titulo">📖 ¿Qué es la Multiplicación?</div>
                <div class="teoria-grid">
                    <div class="teoria-item">
                        <h4>Definición</h4>
                        <p>La multiplicación es una <strong>suma repetida</strong>. Multiplica un número (multiplicando) por otro (multiplicador) para obtener el <strong>producto</strong>.</p>
                    </div>
                    <div class="teoria-item">
                        <h4>Propiedad Conmutativa</h4>
                        <p>El orden de los factores no altera el producto.<br><strong>4 × 6 = 6 × 4 = 24</strong></p>
                    </div>
                    <div class="teoria-item">
                        <h4>Multiplicar por 0 y 1</h4>
                        <p>Cualquier número × 0 = 0.<br>Cualquier número × 1 = ese mismo número.<br><strong>5 × 0 = 0 &nbsp;|&nbsp; 5 × 1 = 5</strong></p>
                    </div>
                    <div class="teoria-item">
                        <h4>Suma Repetida</h4>
                        <p>3 × 4 es lo mismo que sumar 4 tres veces:<br><strong>4 + 4 + 4 = 12</strong></p>
                    </div>
                </div>

                <div class="ejemplo-box" aria-label="Ejemplo visual de multiplicación">
                    <div class="ejemplo-operacion">6 × 4 = 24</div>
                    <p>6 grupos de 4 guerreros = 24 guerreros en total</p>
                </div>
            </div>
        </article>

    </div><!-- /clases-container -->

    <!-- BOTÓN FLOTANTE IR A PRACTICAR -->
    <a href="menuJuego.jsp"
       class="btn-practicar"
       aria-label="Ir a practicar al mapa de juego">
        ⚔️ ¡A Practicar!
    </a>

    <!-- AUDIO FLOTANTE -->
    <div class="audio-control">
        <button id="btnAudio" aria-label="Activar música de fondo">🔊 Música</button>
    </div>

    <script>
        // Audio
        const audio = document.getElementById('audioAmbiente');
        const btnAudio = document.getElementById('btnAudio');
        let audioActivo = false;
        btnAudio.addEventListener('click', () => {
            if (!audioActivo) {
                audio.play();
                btnAudio.textContent = '🔇 Silenciar';
                audioActivo = true;
            } else {
                audio.pause();
                btnAudio.textContent = '🔊 Música';
                audioActivo = false;
            }
        });

        // Alto contraste
        document.getElementById('btnContraste').addEventListener('click', () => {
            document.body.classList.toggle('high-contrast');
            const a = document.body.classList.contains('high-contrast');
            document.getElementById('btnContraste').textContent = a ? '🎨 Normal' : '🎨 Alto Contraste';
        });

        // Texto grande
        document.getElementById('btnTexto').addEventListener('click', () => {
            document.body.classList.toggle('text-large');
            const a = document.body.classList.contains('text-large');
            document.getElementById('btnTexto').textContent = a ? '🔤 Normal' : '🔤 Texto Grande';
        });

        // Scroll suave a secciones
        document.querySelectorAll('a[href^="#"]').forEach(a => {
            a.addEventListener('click', e => {
                e.preventDefault();
                const target = document.querySelector(a.getAttribute('href'));
                if (target) target.scrollIntoView({ behavior: 'smooth', block: 'start' });
            });
        });
    </script>

</body>
</html>