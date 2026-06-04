package config;
import java.sql.Connection;
import java.sql.DriverManager;

public class Conexion {
    private Connection con = null;
    private final String host   = "172.17.42.121";
    private final String puerto = "5432";
    private final String bd     = "BD_matematica";
    private final String user   = "postgres";
    private final String pass   = "1234";
    private final String url = "jdbc:postgresql://" + host + ":" + puerto + "/" + bd;

    public Connection getConnection() {
        try {
            Class.forName("org.postgresql.Driver");
            con = DriverManager.getConnection(url, user, pass);
            System.out.println("Conexión exitosa a ServidorDC ✅");
        } catch (ClassNotFoundException e) {
            System.err.println("Driver JDBC no encontrado: " + e.getMessage());
        } catch (Exception e) {
            System.err.println("Error de conexión: " + e.getMessage());
        }
        return con;
    }
}