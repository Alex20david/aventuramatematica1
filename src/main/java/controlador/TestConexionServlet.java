package controlador;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import config.Conexion;

@WebServlet("/TestConexion")
public class TestConexionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        Conexion conexionConfig = new Conexion();
        Connection cn = conexionConfig.getConnection();

        out.println("<!DOCTYPE html><html><head><title>Test Conexión</title></head>");
        out.println("<body style='font-family:Arial;text-align:center;margin-top:50px;'>");
        out.println("<h1>Aventura Matemática 1</h1>");
        out.println("<h2>Estado de Conexión:</h2>");

        if (cn != null) {
            out.println("<div style='background:#d4edda;color:#155724;padding:20px;border-radius:5px;display:inline-block;'>");
            out.println("<h3>¡CONEXIÓN EXITOSA! ✅</h3>");
            out.println("<p>PostgreSQL conectado correctamente.</p>");
            out.println("</div>");
            try { cn.close(); } catch (Exception e) { e.printStackTrace(); }
        } else {
            out.println("<div style='background:#f8d7da;color:#721c24;padding:20px;border-radius:5px;display:inline-block;'>");
            out.println("<h3>CONEXIÓN FALLIDA ❌</h3>");
            out.println("<p>Revisa la consola de Eclipse para ver el error.</p>");
            out.println("</div>");
        }

        out.println("<br><br><a href='login.jsp'>Volver al Login</a>");
        out.println("</body></html>");
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}