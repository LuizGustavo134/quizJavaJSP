package DAO;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import util.ConectaBD;

public class ExcluirDAO {

    public boolean ExcluirPesquisa(int idPesquisa)
            throws ClassNotFoundException, SQLException {
        String consultarPesquisa =
                "SELECT id_usuario FROM pesquisa WHERE id_pesquisa = ? FOR UPDATE";
        String excluirPesquisa =
                "DELETE FROM pesquisa WHERE id_pesquisa = ?";
        String excluirUsuarioSemPesquisas =
                "DELETE FROM usuario WHERE id = ? "
                + "AND NOT EXISTS (SELECT id_usuario FROM pesquisa WHERE id_usuario = ?)";

        try (Connection conexao = ConectaBD.conectar()) {
            conexao.setAutoCommit(false);

            try {
                int idUsuario;
                try (PreparedStatement consulta =
                        conexao.prepareStatement(consultarPesquisa)) {
                    consulta.setInt(1, idPesquisa);
                    try (ResultSet resultado = consulta.executeQuery()) {
                        if (!resultado.next()) {
                            conexao.rollback();
                            return false;
                        }
                        idUsuario = resultado.getInt("id_usuario");
                    }
                }

                try (PreparedStatement exclusao =
                        conexao.prepareStatement(excluirPesquisa)) {
                    exclusao.setInt(1, idPesquisa);
                    if (exclusao.executeUpdate() != 1) {
                        conexao.rollback();
                        return false;
                    }
                }

                try (PreparedStatement exclusaoUsuario =
                        conexao.prepareStatement(excluirUsuarioSemPesquisas)) {
                    exclusaoUsuario.setInt(1, idUsuario);
                    exclusaoUsuario.setInt(2, idUsuario);
                    exclusaoUsuario.executeUpdate();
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
    }}
    
    
    
    

