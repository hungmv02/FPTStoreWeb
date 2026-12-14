package dal;

import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import model.User;

public class UserDAO extends DBContext {

    private User mapUser(ResultSet rs) throws SQLException {
        return new User(
            rs.getInt("UserId"),
            rs.getInt("RoleId"),
            rs.getString("FullName"),
            rs.getString("Email"),
            rs.getString("Phone"),
            rs.getString("PasswordHash"),
            rs.getString("Gender"),
            rs.getDate("DateOfBirth"),
            rs.getString("AvatarUrl"),
            rs.getBoolean("IsActive")
        );
    }

    public User getById(int userId) {
        String sql = "SELECT UserId, RoleId, FullName, Email, Phone, PasswordHash, Gender, DateOfBirth, AvatarUrl, IsActive "
                   + "FROM dbo.Users WHERE UserId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User login(String email, String password) {
        String sql = "SELECT UserId, RoleId, FullName, Email, Phone, PasswordHash, Gender, DateOfBirth, AvatarUrl, IsActive "
                   + "FROM dbo.Users WHERE Email = ? AND PasswordHash = ? AND IsActive = 1";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateProfile(int userId, String fullName, String phone, String gender, Date dateOfBirth) {
        String sql = "UPDATE dbo.Users SET FullName = ?, Phone = ?, Gender = ?, DateOfBirth = ?, UpdatedAt = SYSDATETIME() "
                   + "WHERE UserId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, fullName.trim());
            ps.setString(2, (phone == null || phone.trim().isEmpty()) ? null : phone.trim());
            ps.setString(3, (gender == null || gender.trim().isEmpty()) ? null : gender.trim());
            if (dateOfBirth == null) ps.setNull(4, Types.DATE);
            else ps.setDate(4, dateOfBirth);
            ps.setInt(5, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updatePassword(int userId, String newPassword) {
        String sql = "UPDATE dbo.Users SET PasswordHash = ?, UpdatedAt = SYSDATETIME() WHERE UserId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, newPassword);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}