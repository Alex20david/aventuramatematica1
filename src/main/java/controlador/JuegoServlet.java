package controlador;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import config.Conexion;

@WebServlet("/JuegoServlet")
public class JuegoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Validar sesión
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("idUsuario") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int idUsuario        = (int) session.getAttribute("idUsuario");
        String operacion     = request.getParameter("operacion");
        int respuestaAlumno  = Integer.parseInt(request.getParameter("respuesta"));
        int resultadoCorrecto = Integer.parseInt(request.getParameter("resultadoCorrecto"));

        Connection cn         = null;
        PreparedStatement ps  = null;
        PreparedStatement psUnlock = null;

        try {
            if (respuestaAlumno == resultadoCorrecto) {
                Conexion con = new Conexion();
                cn = con.getConnection();

                // 1. Aumentar puntaje
                String sqlUpdate = "UPDATE progreso SET puntaje_acumulado = puntaje_acumulado + 10 "
                                 + "WHERE id_usuario = ? AND tipo_operacion = ?";
                ps = cn.prepareStatement(sqlUpdate);
                ps.setInt(1, idUsuario);
                ps.setString(2, operacion);
                ps.executeUpdate();

                // 2. Desbloqueo RESTAS al llegar a 100 puntos en SUMAS
                if (operacion.equals("SUMAS")) {
                    String sqlUnlock = "INSERT INTO progreso (id_usuario, tipo_operacion, nivel_actual, puntaje_acumulado) "
                                     + "SELECT ?, 'RESTAS', 1, 0 WHERE NOT EXISTS "
                                     + "(SELECT 1 FROM progreso WHERE id_usuario = ? AND tipo_operacion = 'RESTAS') "
                                     + "AND (SELECT puntaje_acumulado FROM progreso WHERE id_usuario = ? AND tipo_operacion = 'SUMAS') >= 100";
                    psUnlock = cn.prepareStatement(sqlUnlock);
                    psUnlock.setInt(1, idUsuario);
                    psUnlock.setInt(2, idUsuario);
                    psUnlock.setInt(3, idUsuario);
                    psUnlock.executeUpdate();
                }

                // 3. Desbloqueo MULTIPLICACION al llegar a 200 puntos en RESTAS
                if (operacion.equals("RESTAS")) {
                    String sqlUnlock = "INSERT INTO progreso (id_usuario, tipo_operacion, nivel_actual, puntaje_acumulado) "
                                     + "SELECT ?, 'MULTIPLICACION', 1, 0 WHERE NOT EXISTS "
                                     + "(SELECT 1 FROM progreso WHERE id_usuario = ? AND tipo_operacion = 'MULTIPLICACION') "
                                     + "AND (SELECT puntaje_acumulado FROM progreso WHERE id_usuario = ? AND tipo_operacion = 'RESTAS') >= 200";
                    psUnlock = cn.prepareStatement(sqlUnlock);
                    psUnlock.setInt(1, idUsuario);
                    psUnlock.setInt(2, idUsuario);
                    psUnlock.setInt(3, idUsuario);
                    psUnlock.executeUpdate();
                }

                response.sendRedirect("juego.jsp?op=" + operacion + "&status=correcta");

            } else {
                response.sendRedirect("juego.jsp?op=" + operacion + "&status=incorrecta");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("juego.jsp?op=" + operacion + "&status=error");
        } finally {
            try {
                if (ps != null) ps.close();
                if (psUnlock != null) psUnlock.close();
                if (cn != null) cn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}