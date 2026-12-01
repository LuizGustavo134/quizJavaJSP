package DAO;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import util.ConectaBD;

public class EditarDAO {

    public boolean EditarNome(int idUsuario, String nome)
            throws ClassNotFoundException, SQLException {
        String consultarUsuario = "SELECT id FROM usuario WHERE id = ? FOR UPDATE";
        String atualizarNome = "UPDATE usuario SET nome = ? WHERE id = ?";

        try (Connection conexao = ConectaBD.conectar()) {
            conexao.setAutoCommit(false);

            try {
                try (PreparedStatement consulta =
                        conexao.prepareStatement(consultarUsuario)) {
                    consulta.setInt(1, idUsuario);
                    try (ResultSet resultado = consulta.executeQuery()) {
                        if (!resultado.next()) {
                            conexao.rollback();
                            return false;
                        }
                    }
                }

                try (PreparedStatement atualizacao =
                        conexao.prepareStatement(atualizarNome)) {
                    atualizacao.setString(1, nome);
                    atualizacao.setInt(2, idUsuario);
                    atualizacao.executeUpdate();
                }

                conexao.commit();
                return true;
            } catch (SQLException e) {
                try {
                    conexao.rollback();
                } catch (SQLException erroRollback) {
                    e.addSuppressed(erroRollback);
                }
                throw e;
            }
        }
    }
}
