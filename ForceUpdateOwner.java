import java.sql.*;

public class ForceUpdateOwner {
    public static void main(String[] args) throws Exception {
        Connection userConn = DriverManager.getConnection("jdbc:mysql://localhost:3306/rentIt", "root", "Anurag@11");
        Statement stmt = userConn.createStatement();
        ResultSet rs = stmt.executeQuery("SELECT user_id FROM user WHERE user_email = 'rahul.sharma@gmail.com'");
        if (rs.next()) {
            long rahulId = rs.getLong("user_id");
            System.out.println("Rahul ID: " + rahulId);

            Connection itemConn = DriverManager.getConnection("jdbc:mysql://localhost:3306/rental_item_db", "root",
                    "Anurag@11");
            PreparedStatement ps = itemConn.prepareStatement("UPDATE item SET owner_id = ? WHERE owner_id = 1");
            ps.setLong(1, rahulId);
            int count = ps.executeUpdate();
            System.out.println("Updated " + count + " items to owner ID " + rahulId);
        } else {
            System.out.println("Rahul not found in user table.");
        }
    }
}
