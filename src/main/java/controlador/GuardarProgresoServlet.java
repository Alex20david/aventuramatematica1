package controlador;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import config.Conexion;

@WebServlet("/GuardarProgresoServlet")
public class GuardarProgresoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // ── Umbrales de desbloqueo ────────────────────────────────────────────────
    private static final int XP_DESBLOQUEA_RESTAS = 100;
    private static final int XP_DESBLOQUEA_MULTI  = 200;
    // ─────────────────────────────────────────────────────────────────────────

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("idUsuario") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int    idUsuario    = (Integer) session.getAttribute("idUsuario");
        int    puntosNuevos = Integer.parseInt(request.getParameter("txtPuntos"));
        String operacion    = request.getParameter("txtOperacion");

        Conexion conConfig  = new Conexion();
        Connection cn       = null;

        try {
            cn = conConfig.getConnection();
            cn.setAutoCommit(false); // transacción para que todo se guarde junto

            // ── 1. Leer progreso actual ───────────────────────────────────────
            int  nivelActual   = 1;
            int  puntajeActual = 0;
            boolean existe     = false;

            PreparedStatement psBuscar = cn.prepareStatement(
                "SELECT nivel_actual, puntaje_acumulado FROM progreso " +
                "WHERE id_usuario = ? AND tipo_operacion = ?");
            psBuscar.setInt(1, idUsuario);
            psBuscar.setString(2, operacion);
            ResultSet rs = psBuscar.executeQuery();
            if (rs.next()) {
                nivelActual   = rs.getInt("nivel_actual");
                puntajeActual = rs.getInt("puntaje_acumulado");
                existe        = true;
            }
            rs.close();
            psBuscar.close();

            // ── 2. Calcular nuevo puntaje y nivel ─────────────────────────────
            int nuevoPuntaje = puntajeActual + puntosNuevos;
            // Subir de nivel cada 50 XP acumulados
            int nuevoNivel = Math.max(1, nuevoPuntaje / 50);

            // ── 3. Guardar o insertar progreso ────────────────────────────────
            if (existe) {
                PreparedStatement psAct = cn.prepareStatement(
                    "UPDATE progreso SET nivel_actual = ?, puntaje_acumulado = ?, " +
                    "fecha_partida = CURRENT_TIMESTAMP " +
                    "WHERE id_usuario = ? AND tipo_operacion = ?");
                psAct.setInt(1, nuevoNivel);
                psAct.setInt(2, nuevoPuntaje);
                psAct.setInt(3, idUsuario);
                psAct.setString(4, operacion);
                psAct.executeUpdate();
                psAct.close();
            } else {
                PreparedStatement psIns = cn.prepareStatement(
                    "INSERT INTO progreso (id_usuario, tipo_operacion, nivel_actual, " +
                    "puntaje_acumulado, fecha_partida) VALUES (?, ?, ?, ?, CURRENT_TIMESTAMP)");
                psIns.setInt(1, idUsuario);
                psIns.setString(2, operacion);
                psIns.setInt(3, nuevoNivel);
                psIns.setInt(4, nuevoPuntaje);
                psIns.executeUpdate();
                psIns.close();
            }

            // ── 4. Leer XP actuales de SUMAS y RESTAS para evaluar desbloqueos ─
            int xpSumas  = getXP(cn, idUsuario, "SUMAS");
            int xpRestas = getXP(cn, idUsuario, "RESTAS");

            // Desbloquear RESTAS si SUMAS >= umbral
            if (xpSumas >= XP_DESBLOQUEA_RESTAS) {
                desbloquearSiNoExiste(cn, idUsuario, "RESTAS");
            }

            // Desbloquear MULTIPLICACION si RESTAS >= umbral
            if (xpRestas >= XP_DESBLOQUEA_MULTI) {
                desbloquearSiNoExiste(cn, idUsuario, "MULTIPLICACION");
            }

            // ── 5. Bitácora ───────────────────────────────────────────────────
            PreparedStatement psBit = cn.prepareStatement(
                "INSERT INTO bitacora (id_usuario, accion) VALUES (?, ?)");
            psBit.setInt(1, idUsuario);
            psBit.setString(2, "Completó ronda de " + operacion
                + ". Ganó: " + puntosNuevos + " XP. Total: " + nuevoPuntaje
                + " XP. Nivel: " + nuevoNivel);
            psBit.executeUpdate();
            psBit.close();

            cn.commit(); // confirmar toda la transacción

            // Limpiar atributos de sesión de la ronda
            session.removeAttribute("ronda");
            session.removeAttribute("puntosGanados");

            response.sendRedirect("menuJuego.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            try { if (cn != null) cn.rollback(); } catch (Exception ex) { ex.printStackTrace(); }
            response.sendRedirect("menuJuego.jsp?error=guardado");
        } finally {
            try { if (cn != null) { cn.setAutoCommit(true); cn.close(); } } catch (Exception e) { e.printStackTrace(); }
        }
    }

    // ── Lee el puntaje acumulado de una operación (0 si no existe) ────────────
    private int getXP(Connection cn, int idUsuario, String operacion) throws Exception {
        PreparedStatement ps = cn.prepareStatement(
            "SELECT puntaje_acumulado FROM progreso WHERE id_usuario = ? AND tipo_operacion = ?");
        ps.setInt(1, idUsuario);
        ps.setString(2, operacion);
        ResultSet rs = ps.executeQuery();
        int xp = rs.next() ? rs.getInt("puntaje_acumulado") : 0;
        rs.close();
        ps.close();
        return xp;
    }

    // ── Inserta fila de desbloqueo solo si no existe ya ───────────────────────
    private void desbloquearSiNoExiste(Connection cn, int idUsuario, String operacion) throws Exception {
        PreparedStatement ps = cn.prepareStatement(
            "INSERT INTO progreso (id_usuario, tipo_operacion, nivel_actual, puntaje_acumulado, fecha_partida) " +
            "SELECT ?, ?, 1, 0, CURRENT_TIMESTAMP WHERE NOT EXISTS " +
            "(SELECT 1 FROM progreso WHERE id_usuario = ? AND tipo_operacion = ?)");
        ps.setInt(1, idUsuario);
        ps.setString(2, operacion);
        ps.setInt(3, idUsuario);
        ps.setString(4, operacion);
        ps.executeUpdate();
        ps.close();
    }
}