
package DAO;

import model.PesquisaBean;
import util.ConectaBD;
import java.sql.*;

public class InserirDAO {

    public boolean Inserir(PesquisaBean p)
            throws ClassNotFoundException, SQLException {

        String comando = "INSERT INTO pesquisa "
                + "(nome, email, R1, R2, R3, R4, R5, R6, R7, R8) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (
            Connection conexao = ConectaBD.conectar();
            PreparedStatement sql = conexao.prepareStatement(comando)
        ) {

            sql.setString(1, p.getNome());
            sql.setString(2, p.getEmail());

            sql.setInt(3, p.getR1());
            sql.setInt(4, p.getR2());
            sql.setInt(5, p.getR3());
            sql.setInt(6, p.getR4());
            sql.setInt(7, p.getR5());
            sql.setInt(8, p.getR6());
            sql.setInt(9, p.getR7());
            sql.setInt(10, p.getR8());

            sql.executeUpdate();

            return true;

        } catch (SQLException e) {

            System.out.println("Erro ao inserir pesquisa: " + e);

            return false;
        }
    }
}
