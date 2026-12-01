package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class ConectaBD {

    public static Connection conectar()
            throws ClassNotFoundException, SQLException {

        // Carrega o driver JDBC do MySQL
        Class.forName("com.mysql.cj.jdbc.Driver");

        // Dados de conexão
        String url = "jdbc:mysql://localhost:3306/quizJSP";
        String usuario = "root";
        String senha = "";

        // Retorna a conexão estabelecida
        return DriverManager.getConnection(url, usuario, senha);
    }
}