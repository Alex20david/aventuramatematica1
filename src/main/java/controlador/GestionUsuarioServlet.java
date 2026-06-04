package controlador;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import config.Conexion;

@WebServlet("/GestionUsuarioServlet")
public class GestionUsuarioServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String accion  = request.getParameter("accion");
        String idParam = request.getParameter("id");

        if (accion == null || idParam == null) {
            response.sendRedirect("adminGestion.jsp");
            return;
        }

        int id = Integer.parseInt(idParam);
        Connection cn    = null;
        PreparedStatement ps    = null;
        PreparedStatement psBit = null;

        try {
            Conexion con = new Conexion();
            cn = con.getConnection();

            boolean nuevoEstado = accion.equals("activar");
            String sql = "UPDATE usuarios SET activo = ? WHERE id_usuario = ?";
            ps = cn.prepareStatement(sql);
            ps.setBoolean(1, nuevoEstado);
            ps.setInt(2, id);
            ps.executeUpdate();

            String mensaje = nuevoEstado ? "Usuario reactivado por admin" : "Usuario bloqueado por admin";
            String sqlBit = "INSERT INTO bitacora (id_usuario, accion) VALUES (?, ?)";
            psBit = cn.prepareStatement(sqlBit);
            psBit.setInt(1, id);
            psBit.setString(2, mensaje);
            psBit.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try {
                if (ps != null) ps.close();
                if (psBit != null) psBit.close();
                if (cn != null) cn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect("adminGestion.jsp");
    }
}