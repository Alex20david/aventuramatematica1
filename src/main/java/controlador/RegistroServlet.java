package controlador;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import config.Conexion;

@WebServlet("/RegistroServlet")
public class RegistroServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String nombre   = request.getParameter("txtNombre");
        String apellido = request.getParameter("txtApellido");
        String email    = request.getParameter("txtEmail");
        String clave    = request.getParameter("txtClave");
        int idRolEstudiante = 2;

        Conexion conConfig = new Conexion();
        Connection cn = null;
        PreparedStatement psUser     = null;
        PreparedStatement psProgreso = null;
        PreparedStatement psBitacora = null;
        ResultSet rs = null;

        try {
            cn = conConfig.getConnection();
            cn.setAutoCommit(false);

            // 1. Insertar usuario
            String sqlUser = "INSERT INTO usuarios (nombre, apellido, usuario, clave, id_rol) "
                           + "VALUES (?, ?, ?, ?, ?) RETURNING id_usuario";
            psUser = cn.prepareStatement(sqlUser);
            psUser.setString(1, nombre);
            psUser.setString(2, apellido);
            psUser.setString(3, email);
            psUser.setString(4, clave);
            psUser.setInt(5, idRolEstudiante);

            rs = psUser.executeQuery();
            int nuevoIdUsuario = 0;
            if (rs.next()) {
                nuevoIdUsuario = rs.getInt(1);
            }

            // 2. Crear progreso inicial en SUMAS
            String sqlProgreso = "INSERT INTO progreso (id_usuario, tipo_operacion, nivel_actual, puntaje_acumulado) "
                               + "VALUES (?, 'SUMAS', 1, 0)";
            psProgreso = cn.prepareStatement(sqlProgreso);
            psProgreso.setInt(1, nuevoIdUsuario);
            psProgreso.executeUpdate();

            // 3. Registrar en bitácora
            String sqlBitacora = "INSERT INTO bitacora (id_usuario, accion) VALUES (?, 'Nuevo usuario registrado')";
            psBitacora = cn.prepareStatement(sqlBitacora);
            psBitacora.setInt(1, nuevoIdUsuario);
            psBitacora.executeUpdate();

            cn.commit();
            response.sendRedirect("login.jsp?registro=exitoso");

        } catch (Exception e) {
            System.err.println("Error en Registro: " + e.getMessage());
            try {
                if (cn != null) cn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            response.sendRedirect("registro.jsp?error=true");
        } finally {
            try {
                if (rs != null) rs.close();
                if (psUser != null) psUser.close();
                if (psProgreso != null) psProgreso.close();
                if (psBitacora != null) psBitacora.close();
                if (cn != null) cn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}