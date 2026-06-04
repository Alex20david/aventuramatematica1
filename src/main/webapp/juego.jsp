<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, config.Conexion" %>
<%
    HttpSession sesion = request.getSession(false);
    if (sesion == null || sesion.getAttribute("nombreUsuario") == null 
        || !sesion.getAttribute("rolUsuario").toString().equals("ESTUDIANTE")) {
        response.sendRedirect("login.jsp");
        return;
    }

    String operacion = request.getParameter("op");
    if (operacion == null) operacion = "SUMAS";

    // Resetear sesión si es entrada nueva (GET)
    if (request.getMethod().equalsIgnoreCase("GET")) {
        sesion.setAttribute("ronda", 1);
        sesion.setAttribute("puntosGanados", 0);
    }

    if (sesion.getAttribute("ronda") == null) {
        sesion.setAttribute("ronda", 1);
        sesion.setAttribute("puntosGanados", 0);
    }

    int rondaActual = (Integer) sesion.getAttribute("ronda");
    int puntosRonda = (Integer) sesion.getAttribute("puntosGanados");
    int idUsuario   = (Integer) sesion.getAttribute("idUsuario");

    String feedback      = "";
    String feedbackClass = "";
    boolean juegoTerminado = false;

    if (request.getMethod().equalsIgnoreCase("POST")) {
        int num1              = Integer.parseInt(request.getParameter("hidNum1"));
        int num2              = Integer.parseInt(request.getParameter("hidNum2"));
        int resultadoCorrecto = Integer.parseInt(request.getParameter("hidResultado"));
        String txtRespuesta   = request.getParameter("txtRespuesta");

        if (txtRespuesta != null && !txtRespuesta.trim().isEmpty()) {
            if (Integer.parseInt(txtRespuesta.trim()) == resultadoCorrecto) {
                puntosRonda += 10;
                sesion.setAttribute("puntosGanados", puntosRonda);
                feedback      = "Excelente tiro! +10 XP";
                feedbackClass = "feedback-success";
            } else {
                feedback      = "El monstruo esquivo tu ataque. Era " + resultadoCorrecto;
                feedbackClass = "feedback-error";
            }
            rondaActual++;
            sesion.setAttribute("ronda", rondaActual);
            if (rondaActual > 5) juegoTerminado = true;
        }
    }

    int n1, n2;
    if ("MULTIPLICACION".equals(operacion)) {
        n1 = (int)(Math.random() * 10) + 1;
        n2 = (int)(Math.random() * 10) + 1;
    } else {
        n1 = (int)(Math.random() * 25) + 1;
        n2 = (int)(Math.random() * 25) + 1;
    }

    int res = 0;
    String simbolo     = "";
    String simboloJson = "";

    if ("SUMAS".equals(operacion)) {
        res = n1 + n2; simbolo = "+"; simboloJson = "+";
    } else if ("RESTAS".equals(operacion)) {
        if (n1 < n2) { int tmp = n1; n1 = n2; n2 = tmp; }
        res = n1 - n2; simbolo = "-"; simboloJson = "-";
    } else if ("MULTIPLICACION".equals(operacion)) {
        res = n1 * n2; simbolo = "x"; simboloJson = "x";
    }

    // ── CONSULTAR PROGRESO DEL USUARIO DESDE LA BD ───────────────────────────
    int ptsSumas  = 0, ptsRestas  = 0, ptsMulti  = 0;
    int nivelSumas = 0, nivelRestas = 0, nivelMulti = 0;
    // Meta de puntos para desbloquear siguiente módulo
    final int META_PUNTOS = 200;

    Connection cnProg = null;
    PreparedStatement psProg = null;
    ResultSet rsProg = null;
    try {
        Conexion conConfig = new Conexion();
        cnProg = conConfig.getConnection();
        String sqlProg = "SELECT tipo_operacion, nivel_actual, puntaje_acumulado "
                       + "FROM progreso WHERE id_usuario = ?";
        psProg = cnProg.prepareStatement(sqlProg);
        psProg.setInt(1, idUsuario);
        rsProg = psProg.executeQuery();
        while (rsProg.next()) {
            String tipo = rsProg.getString("tipo_operacion");
            int pts  = rsProg.getInt("puntaje_acumulado");
            int nvl  = rsProg.getInt("nivel_actual");
            if ("SUMAS".equals(tipo))        { ptsSumas  = pts; nivelSumas  = nvl; }
            else if ("RESTAS".equals(tipo))  { ptsRestas = pts; nivelRestas = nvl; }
            else if ("MULTIPLICACION".equals(tipo)) { ptsMulti  = pts; nivelMulti  = nvl; }
        }
    } catch (Exception e) {
        System.err.println("Error leyendo progreso: " + e.getMessage());
    } finally {
        try { if (rsProg  != null) rsProg.close();  } catch (Exception e) {}
        try { if (psProg  != null) psProg.close();  } catch (Exception e) {}
        try { if (cnProg  != null) cnProg.close();  } catch (Exception e) {}
    }
    // ─────────────────────────────────────────────────────────────────────────

    // ── RESPUESTA JSON PARA AJAX ──────────────────────────────────────────────
    if ("fetch".equals(request.getHeader("X-Requested-With"))) {
        response.setContentType("application/json; charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        String fb = feedback.replace("\\","\\\\").replace("\"","\\\"");
        out.print("{");
        out.print("\"feedback\":\""      + fb            + "\",");
        out.print("\"feedbackClass\":\"" + feedbackClass  + "\",");
        out.print("\"juegoTerminado\":"  + juegoTerminado + ",");
        out.print("\"ronda\":"           + rondaActual    + ",");
        out.print("\"puntos\":"          + puntosRonda    + ",");
        out.print("\"n1\":"              + n1             + ",");
        out.print("\"n2\":"              + n2             + ",");
        out.print("\"simbolo\":\""       + simboloJson    + "\",");
        out.print("\"res\":"             + res            + ",");
        out.print("\"operacion\":\""     + operacion      + "\",");
        out.print("\"vidaHeroe\":"       + Math.max(100 - (rondaActual * 10), 20) + ",");
        out.print("\"vidaMonstruo\":"    + Math.max(100 - (puntosRonda * 2), 5));
        out.print("}");
        return;
    }
    // ─────────────────────────────────────────────────────────────────────────

    // Porcentajes para las barras de progreso
    int pctSumas  = Math.min((ptsSumas  * 100) / META_PUNTOS, 100);
    int pctRestas = Math.min((ptsRestas * 100) / META_PUNTOS, 100);
    int pctMulti  = Math.min((ptsMulti  * 100) / META_PUNTOS, 100);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Batalla Matemática - <%= operacion %></title>
    <link rel="stylesheet" href="recursos/css/batalla.css">
    <script type="importmap">
        {
            "imports": {
                "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
                "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
            }
        }
    </script>
</head>
<body>

    <audio id="audioBatalla" loop>
        <source src="recursos/multimedia/batalla.mpeg" type="audio/mpeg">
    </audio>

    <div class="game-card" role="main">

        <!-- ACCESIBILIDAD -->
        <div class="accessibility-panel" role="toolbar" aria-label="Opciones de accesibilidad">
            <span>⌨️ Teclado: [Tab] Navegar | [Enter] Atacar</span>
            <button class="btn-access" id="btnContraste" aria-label="Activar modo alto contraste">🎨 Alto Contraste</button>
            <button class="btn-access" id="btnTexto"    aria-label="Aumentar tamaño del texto">🔤 Texto Grande</button>
            <button class="btn-access" id="btnAudio"    aria-label="Activar música de batalla">🔊 Música Batalla</button>
            <button class="btn-access" id="btnProgreso" aria-label="Ver mi progreso">📊 Mi Progreso</button>
        </div>

        <!-- PANEL DE PROGRESO (oculto por defecto, toggle con botón) -->
        <div id="panelProgreso" style="display:none;">
            <h3 style="text-align:center; margin-bottom:12px; color:#ffb86c;">
                ⚔️ Tu Progreso de Batalla
            </h3>

            <!-- SUMAS -->
            <div class="prog-item">
                <div class="prog-header">
                    <span>➕ Sumas</span>
                    <span class="prog-pts"><%= ptsSumas %> / <%= META_PUNTOS %> XP &nbsp;|&nbsp; Nivel <%= nivelSumas %></span>
                </div>
                <div class="prog-barra-bg">
                    <div class="prog-barra-fill prog-verde" style="width:<%= pctSumas %>%"></div>
                </div>
                <div class="prog-estado">
                    <% if (pctSumas >= 100) { %>
                        <span class="prog-tag prog-desbloqueado">✅ ¡Módulo desbloqueado!</span>
                    <% } else { %>
                        <span class="prog-tag prog-pendiente">🔒 Faltan <%= META_PUNTOS - ptsSumas %> XP para desbloquear</span>
                    <% } %>
                </div>
            </div>

            <!-- RESTAS -->
            <div class="prog-item">
                <div class="prog-header">
                    <span>➖ Restas</span>
                    <span class="prog-pts"><%= ptsRestas %> / <%= META_PUNTOS %> XP &nbsp;|&nbsp; Nivel <%= nivelRestas %></span>
                </div>
                <div class="prog-barra-bg">
                    <div class="prog-barra-fill prog-rojo" style="width:<%= pctRestas %>%"></div>
                </div>
                <div class="prog-estado">
                    <% if (pctRestas >= 100) { %>
                        <span class="prog-tag prog-desbloqueado">✅ ¡Módulo desbloqueado!</span>
                    <% } else { %>
                        <span class="prog-tag prog-pendiente">🔒 Faltan <%= META_PUNTOS - ptsRestas %> XP para desbloquear</span>
                    <% } %>
                </div>
            </div>

            <!-- MULTIPLICACION -->
            <div class="prog-item">
                <div class="prog-header">
                    <span>✖️ Multiplicación</span>
                    <span class="prog-pts"><%= ptsMulti %> / <%= META_PUNTOS %> XP &nbsp;|&nbsp; Nivel <%= nivelMulti %></span>
                </div>
                <div class="prog-barra-bg">
                    <div class="prog-barra-fill prog-amarillo" style="width:<%= pctMulti %>%"></div>
                </div>
                <div class="prog-estado">
                    <% if (pctMulti >= 100) { %>
                        <span class="prog-tag prog-desbloqueado">✅ ¡Módulo desbloqueado!</span>
                    <% } else { %>
                        <span class="prog-tag prog-pendiente">🔒 Faltan <%= META_PUNTOS - ptsMulti %> XP para desbloquear</span>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- CAMPO DE BATALLA 3D -->
        <div id="escena3d" role="img" aria-label="Campo de batalla 3D — arrastra para rotar, scroll para zoom">
            <div class="personaje-label" id="labelHeroe">⚔️ Tu Héroe</div>
            <div class="personaje-label" id="labelMonstruo">👾 Leocetus</div>
            <!-- Hint de controles -->
            <div id="hint3d">🖱️ Arrastra · Scroll zoom · Clic der. mover</div>
            <!-- Barras de vida -->
            <div class="vida-container" id="vidaHeroe">
                <span>HP Héroe</span>
                <div class="vida-barra">
                    <div class="vida-fill vida-verde" id="barraHeroe"
                         style="width:<%= Math.max(100 - (rondaActual * 10), 20) %>%"></div>
                </div>
            </div>
            <div class="vida-container" id="vidaMonstruo">
                <span>HP Leocetus</span>
                <div class="vida-barra">
                    <div class="vida-fill vida-roja" id="barraMonstruo"
                         style="width:<%= Math.max(100 - (puntosRonda * 2), 5) %>%"></div>
                </div>
            </div>
        </div>

        <!-- ZONA DE JUEGO -->
        <div id="zonaJuego">
            <div class="level-badge" id="progresoDiv">
                Pregunta: <%= rondaActual %> / 5 | <%= operacion %>
            </div>

            <div class="operation-box" id="operacionBox" aria-live="polite">
                <%= n1 %> <%= simbolo %> <%= n2 %> = ?
            </div>

            <form id="formJuego" autocomplete="off" aria-label="Formulario de respuesta">
                <input type="hidden" name="hidNum1"      id="hidNum1"      value="<%= n1 %>">
                <input type="hidden" name="hidNum2"      id="hidNum2"      value="<%= n2 %>">
                <input type="hidden" name="hidResultado" id="hidResultado" value="<%= res %>">
                <input type="number"
                       name="txtRespuesta"
                       id="txtRespuesta"
                       class="input-answer"
                       aria-label="Ingresa tu respuesta"
                       placeholder="Tu respuesta..."
                       required autofocus>
                <button type="submit" class="btn-action btn-submit">
                    Lanzar Ataque 💥
                </button>
            </form>

            <div class="feedback-msg" id="feedbackDiv" role="alert" style="display:none;"></div>

            <a href="menuJuego.jsp" class="btn-back" aria-label="Escapar al mapa principal">
                ⬅️ Escapar al Mapa
            </a>
        </div>

        <!-- ZONA DE VICTORIA -->
        <div id="zonaVictoria" style="display:none; text-align:center;">
            <div class="level-badge" style="background:#ffb86c; color:#111;" role="alert">¡Victoria!</div>
            <h2>⚔️ Fin de la Batalla 🛡️</h2>
            <div class="operation-box" id="puntosFinales" style="font-size:2.5rem;">0 XP</div>
            <form action="<%= request.getContextPath() %>/GuardarProgresoServlet" method="POST">
                <input type="hidden" name="txtPuntos"    id="txtPuntosFinales" value="0">
                <input type="hidden" name="txtOperacion" value="<%= operacion %>">
                <button type="submit" class="btn-action btn-submit" style="background:#ffb86c; color:#111;">
                    Guardar Progreso 💾
                </button>
            </form>
        </div>

    </div><!-- /game-card -->

    <style>
        /* ── ESCENA 3D ── */
        #escena3d {
            width: 100%; height: 320px;
            background: linear-gradient(180deg, #0a0a2e 0%, #1a0530 50%, #2d1b00 100%);
            border-radius: 12px; margin-bottom: 20px;
            border: 2px solid rgba(255,100,100,0.3);
            overflow: hidden; position: relative;
            box-shadow: 0 0 30px rgba(255,50,50,0.2);
            cursor: grab;
        }
        #escena3d:active { cursor: grabbing; }
        #hint3d {
            position: absolute; bottom: 48px; left: 50%;
            transform: translateX(-50%);
            background: rgba(0,0,0,0.6);
            color: #aaa; font-size: 0.7rem;
            padding: 3px 10px; border-radius: 20px;
            z-index: 10; pointer-events: none;
            white-space: nowrap;
        }
        .personaje-label {
            position: absolute; top: 10px;
            background: rgba(0,0,0,0.7); color: #fff;
            padding: 4px 12px; border-radius: 20px;
            font-size: 0.8rem; font-weight: bold;
            z-index: 10; pointer-events: none;
        }
        #labelHeroe    { left: 10px;  color: #2ecc71; border: 1px solid #2ecc71; }
        #labelMonstruo { right: 10px; color: #e74c3c; border: 1px solid #e74c3c; }
        .vida-container {
            position: absolute; bottom: 10px; width: 35%;
            z-index: 10; pointer-events: none;
        }
        #vidaHeroe    { left: 10px; }
        #vidaMonstruo { right: 10px; text-align: right; }
        .vida-container span { font-size: 0.7rem; color: #ccc; display: block; margin-bottom: 3px; }
        .vida-barra { height: 8px; background: rgba(255,255,255,0.2); border-radius: 10px; overflow: hidden; }
        .vida-fill  { height: 100%; border-radius: 10px; transition: width 0.5s ease; }
        .vida-verde { background: linear-gradient(90deg, #2ecc71, #27ae60); }
        .vida-roja  { background: linear-gradient(90deg, #e74c3c, #c0392b); }

        /* ── PANEL DE PROGRESO ── */
        #panelProgreso {
            background: rgba(0,0,0,0.45);
            border: 1px solid rgba(255,184,108,0.4);
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 18px;
            backdrop-filter: blur(6px);
        }
        .prog-item {
            margin-bottom: 14px;
        }
        .prog-item:last-child { margin-bottom: 0; }
        .prog-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 6px;
            font-size: 0.9rem;
            font-weight: bold;
            color: #fff;
        }
        .prog-pts {
            font-size: 0.78rem;
            color: #ffb86c;
            font-weight: normal;
        }
        .prog-barra-bg {
            height: 10px;
            background: rgba(255,255,255,0.15);
            border-radius: 10px;
            overflow: hidden;
            margin-bottom: 5px;
        }
        .prog-barra-fill {
            height: 100%;
            border-radius: 10px;
            transition: width 0.6s ease;
        }
        .prog-verde   { background: linear-gradient(90deg, #2ecc71, #27ae60); }
        .prog-rojo    { background: linear-gradient(90deg, #e74c3c, #c0392b); }
        .prog-amarillo{ background: linear-gradient(90deg, #f1c40f, #e67e22); }
        .prog-estado  { font-size: 0.75rem; }
        .prog-tag {
            display: inline-block;
            padding: 2px 10px;
            border-radius: 20px;
            font-weight: bold;
        }
        .prog-desbloqueado { background: rgba(46,204,113,0.2); color: #2ecc71; border: 1px solid #2ecc71; }
        .prog-pendiente    { background: rgba(231,76,60,0.15);  color: #e74c3c; border: 1px solid #e74c3c; }
    </style>

    <script type="module">
        import * as THREE from 'three';
        import { GLTFLoader }   from 'three/addons/loaders/GLTFLoader.js';
        import { OrbitControls } from 'three/addons/controls/OrbitControls.js';

        // ===== AUDIO =====
        const audioBatalla = document.getElementById('audioBatalla');
        const btnAudio     = document.getElementById('btnAudio');
        let audioActivo    = false;
        btnAudio.addEventListener('click', () => {
            if (!audioActivo) {
                audioBatalla.play();
                btnAudio.textContent = '🔇 Silenciar';
                audioActivo = true;
            } else {
                audioBatalla.pause();
                btnAudio.textContent = '🔊 Música Batalla';
                audioActivo = false;
            }
        });

        // ===== ACCESIBILIDAD =====
        document.getElementById('btnContraste').addEventListener('click', () => {
            document.body.classList.toggle('high-contrast');
            const a = document.body.classList.contains('high-contrast');
            document.getElementById('btnContraste').textContent = a ? '🎨 Normal' : '🎨 Alto Contraste';
        });
        document.getElementById('btnTexto').addEventListener('click', () => {
            document.body.classList.toggle('text-large');
            const a = document.body.classList.contains('text-large');
            document.getElementById('btnTexto').textContent = a ? '🔤 Normal' : '🔤 Texto Grande';
        });

        // ===== TOGGLE PANEL PROGRESO =====
        const btnProgreso   = document.getElementById('btnProgreso');
        const panelProgreso = document.getElementById('panelProgreso');
        btnProgreso.addEventListener('click', () => {
            const visible = panelProgreso.style.display !== 'none';
            panelProgreso.style.display = visible ? 'none' : 'block';
            btnProgreso.textContent = visible ? '📊 Mi Progreso' : '📊 Ocultar';
        });

        // ===== ESCENA 3D =====
        const container    = document.getElementById('escena3d');
        const escena       = new THREE.Scene();
        escena.background  = new THREE.Color(0x050510);
        escena.fog         = new THREE.FogExp2(0x110022, 0.08);

        const camara = new THREE.PerspectiveCamera(60, container.clientWidth / 320, 0.1, 1000);
        camara.position.set(0, 1.8, 3.5);

        const renderizador = new THREE.WebGLRenderer({ antialias: true, alpha: true });
        renderizador.setSize(container.clientWidth, 320);
        renderizador.shadowMap.enabled = true;
        container.appendChild(renderizador.domElement);

        // ── OrbitControls: rotar, zoom y mover la escena ──
        const controles = new OrbitControls(camara, renderizador.domElement);
        controles.enableDamping  = true;   // movimiento suave
        controles.dampingFactor  = 0.08;
        controles.minDistance    = 1.5;    // zoom mínimo
        controles.maxDistance    = 10;     // zoom máximo
        controles.maxPolarAngle  = Math.PI / 1.8; // no pasar por debajo del suelo
        controles.target.set(0, 0.5, 0);
        controles.update();

        // Ocultar hint al primer uso
        const hint3d = document.getElementById('hint3d');
        renderizador.domElement.addEventListener('pointerdown', () => {
            hint3d.style.opacity = '0';
            hint3d.style.transition = 'opacity 0.5s';
        }, { once: true });

        // Luces
        escena.add(new THREE.AmbientLight(0x334466, 1.5));
        const luzDir = new THREE.DirectionalLight(0xffffff, 2);
        luzDir.position.set(5, 10, 5); luzDir.castShadow = true;
        escena.add(luzDir);
        const luzRoja = new THREE.PointLight(0xff2200, 2, 8);
        luzRoja.position.set(0, -1, 0);
        escena.add(luzRoja);
        const luzAzul = new THREE.PointLight(0x0044ff, 1.5, 5);
        luzAzul.position.set(-2, 1, 1);
        escena.add(luzAzul);

        let mixers = [];
        const reloj  = new THREE.Clock();
        const loader = new GLTFLoader();

        loader.load('recursos/modelos/isla.glb', (gltf) => {
            const arena = gltf.scene;
            arena.scale.set(10, 10, 10);
            arena.rotation.y = THREE.MathUtils.degToRad(85);
            arena.receiveShadow = true;
            escena.add(arena);
        }, undefined, (err) => console.warn('isla:', err));

        loader.load('recursos/modelos/monstruo.glb', (gltf) => {
            const monstruo = gltf.scene;
            monstruo.scale.set(0.25, 0.25, 0.25);
            monstruo.position.set(1.2, 0, 0);
            monstruo.rotation.y = THREE.MathUtils.degToRad(-110);
            monstruo.castShadow = true;
            escena.add(monstruo);
            if (gltf.animations.length > 0) {
                const m = new THREE.AnimationMixer(monstruo);
                gltf.animations.forEach(clip => m.clipAction(clip).play());
                mixers.push(m);
            }
        }, undefined, (err) => console.warn('monstruo:', err));

        loader.load('recursos/modelos/caballero.glb', (gltf) => {
            const heroe = gltf.scene;
            heroe.scale.set(0.25, 0.25, 0.25);
            heroe.position.set(-1.2, 0, 0);
            heroe.rotation.y = THREE.MathUtils.degToRad(70);
            heroe.castShadow = true;
            escena.add(heroe);
            if (gltf.animations.length > 0) {
                const m = new THREE.AnimationMixer(heroe);
                gltf.animations.forEach(clip => m.clipAction(clip).play());
                mixers.push(m);
            }
        }, undefined, (err) => console.warn('caballero:', err));

        // Estrellas
        const geoE = new THREE.BufferGeometry();
        const posE = new Float32Array(300 * 3);
        for (let i = 0; i < 300 * 3; i++) posE[i] = (Math.random() - 0.5) * 20;
        geoE.setAttribute('position', new THREE.BufferAttribute(posE, 3));
        escena.add(new THREE.Points(geoE, new THREE.PointsMaterial({ color: 0xffffff, size: 0.05 })));

        function animar() {
            requestAnimationFrame(animar);
            const delta = reloj.getDelta();
            mixers.forEach(m => m.update(delta));
            controles.update(); // necesario para damping
            luzRoja.intensity = 1.5 + Math.sin(Date.now() * 0.003) * 0.8;
            renderizador.render(escena, camara);
        }
        animar();

        window.addEventListener('resize', () => {
            camara.aspect = container.clientWidth / 320;
            camara.updateProjectionMatrix();
            renderizador.setSize(container.clientWidth, 320);
        });

        // ===== AJAX: enviar respuesta SIN recargar =====
        const formJuego      = document.getElementById('formJuego');
        const inputRespuesta = document.getElementById('txtRespuesta');
        const feedbackDiv    = document.getElementById('feedbackDiv');
        const op             = new URLSearchParams(window.location.search).get('op') || 'SUMAS';

        async function enviarRespuesta() {
            const valor = inputRespuesta.value.trim();
            if (!valor) return;

            const params = new URLSearchParams({
                op,
                hidNum1:      document.getElementById('hidNum1').value,
                hidNum2:      document.getElementById('hidNum2').value,
                hidResultado: document.getElementById('hidResultado').value,
                txtRespuesta: valor
            });

            try {
                const respuesta = await fetch('juego.jsp', {
                    method: 'POST',
                    headers: {
                        'Content-Type':      'application/x-www-form-urlencoded',
                        'X-Requested-With':  'fetch'
                    },
                    body: params.toString()
                });

                const data = await respuesta.json();

                // Feedback
                if (data.feedback) {
                    feedbackDiv.textContent   = data.feedback;
                    feedbackDiv.className     = 'feedback-msg ' + data.feedbackClass;
                    feedbackDiv.style.display = 'block';
                }

                // Barras de vida
                document.getElementById('barraHeroe').style.width    = data.vidaHeroe    + '%';
                document.getElementById('barraMonstruo').style.width = data.vidaMonstruo + '%';

                if (data.juegoTerminado) {
                    document.getElementById('zonaJuego').style.display    = 'none';
                    document.getElementById('zonaVictoria').style.display = 'block';
                    document.getElementById('puntosFinales').textContent  = data.puntos + ' XP';
                    document.getElementById('txtPuntosFinales').value     = data.puntos;
                } else {
                    const sim = data.simbolo === 'x' ? '×' : data.simbolo;
                    document.getElementById('operacionBox').textContent =
                        data.n1 + ' ' + sim + ' ' + data.n2 + ' = ?';
                    document.getElementById('hidNum1').value      = data.n1;
                    document.getElementById('hidNum2').value      = data.n2;
                    document.getElementById('hidResultado').value = data.res;
                    document.getElementById('progresoDiv').textContent =
                        'Pregunta: ' + data.ronda + ' / 5 | ' + data.operacion;
                    inputRespuesta.value = '';
                    inputRespuesta.focus();
                }

            } catch (err) {
                console.error('Error AJAX:', err);
            }
        }

        formJuego.addEventListener('submit', (e) => {
            e.preventDefault();
            enviarRespuesta();
        });

        inputRespuesta.addEventListener('keydown', (e) => {
            if (e.key === 'Enter') {
                e.preventDefault();
                enviarRespuesta();
            }
        });

    </script>

</body>
</html>
