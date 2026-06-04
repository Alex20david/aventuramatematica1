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

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String txtUser = request.getParameter("txtUsuario");
        String txtPass = request.getParameter("txtClave");

        Conexion conConfig = new Conexion();
        Connection cn = null;
        PreparedStatement ps = null;
        PreparedStatement psBitacora = null;
        ResultSet rs = null;

        try {
            cn = conConfig.getConnection();
            String sql = "SELECT u.id_usuario, u.nombre, u.apellido, u.usuario, r.nombre_rol, u.id_rol, u.activo "
                       + "FROM usuarios u "
                       + "INNER JOIN roles r ON u.id_rol = r.id_rol "
                       + "WHERE u.usuario = ? AND u.clave = ?";
            ps = cn.prepareStatement(sql);
            ps.setString(1, txtUser);
            ps.setString(2, txtPass);
            rs = ps.executeQuery();

            if (rs.next()) {
                boolean estaActivo = rs.getBoolean("activo");
                if (!estaActivo) {
                    request.setAttribute("error", "¡Cuenta bloqueada! Contacte al administrador.");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                    return;
                }

                int idUsuario = rs.getInt("id_usuario");
                String nombreCompleto = rs.getString("nombre") + " " + rs.getString("apellido");
                String rol = rs.getString("nombre_rol");
                int idRol = rs.getInt("id_rol");

                HttpSession session = request.getSession();
                session.setAttribute("idUsuario", idUsuario);
                session.setAttribute("nombreUsuario", nombreCompleto);
                session.setAttribute("rolUsuario", rol);
                session.setAttribute("idRol", idRol);

                String sqlBitacora = "INSERT INTO bitacora (id_usuario, accion) VALUES (?, ?)";
                psBitacora = cn.prepareStatement(sqlBitacora);
                psBitacora.setInt(1, idUsuario);
                psBitacora.setString(2, "Inicio de sesión - Rol: " + rol);
                psBitacora.executeUpdate();

                // ✅ ESTUDIANTE → clases.jsp
                if (rol.equalsIgnoreCase("DOCENTE") || rol.equalsIgnoreCase("ADMIN")) {
                    response.sendRedirect("panelDocente.jsp");
                } else {
                    response.sendRedirect("clases.jsp");
                }

            } else {
                request.setAttribute("error", "Usuario o contraseña incorrectos.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }

        } catch (Exception e) {
            System.err.println("Error en LoginServlet: " + e.getMessage());
            request.setAttribute("error", "Error interno en el servidor.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (psBitacora != null) psBitacora.close();
                if (cn != null) cn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }
}