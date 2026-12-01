
package DAO;

import model.Entrevistado;
import util.ConectaBD;
import java.sql.*;

public class InserirDAO {

    public boolean Inserir(Entrevistado p)
            throws ClassNotFoundException {

        String sqlUsuario = 
                "INSERT INTO usuario (nome) VALUES (?)";

        String sqlPesquisa =
                "INSERT INTO pesquisa "
                + "(id_usuario, r1, r2, r3, r4, r5, r6, r7, r8) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conexao = ConectaBD.conectar()) {

            // Inicia uma transação
            conexao.setAutoCommit(false);

            try {

                int idUsuario;

                // 1. Cadastra o usuário
                try (PreparedStatement sql = conexao.prepareStatement(
                        sqlUsuario, Statement.RETURN_GENERATED_KEYS)) {

                    sql.setString(1, p.getNome());
                    sql.executeUpdate();

                    // Recupera o ID gerado pelo MySQL
                    try (ResultSet resultado = sql.getGeneratedKeys()) {

                        if (!resultado.next()) {
                            throw new SQLException("ID do usuário não gerado.");
                        }

                        idUsuario = resultado.getInt(1);
                    }
                }

                // 2. Cadastra as respostas
                try (PreparedStatement sql = conexao.prepareStatement(sqlPesquisa)) {
                    
                sql.setInt(1, idUsuario);
                
                sql.setString(2, p.getR1());
                sql.setString(3, p.getR2());
                sql.setString(4, p.getR3());
                sql.setString(5, p.getR4());
                sql.setString(6, p.getR5());
                sql.setString(7, p.getR6());
                sql.setString(8, p.getR7());
                sql.setString(9, p.getR8());

                    sql.executeUpdate();
                }

                // Confirma os dois INSERTs
                conexao.commit();

                return true;

            } catch (SQLException e) {

                // Se algo falhar, desfaz as operações
                conexao.rollback();

                throw e;
            }

        } catch (SQLException e) {

            System.out.println("Erro ao inserir pesquisa: " + e);
            return false;
        }
    }
}
