import java.sql.*;
import java.util.*;
import java.text.DecimalFormat;
import java.util.UUID;

public class TicketGeneratorJDBC {

    // Function to zero pad numbers
    public static String zeroPad(int number, int dlen) {
        String pattern = "";
        for (int i = 0; i < dlen; i++) pattern += "0";
        DecimalFormat df = new DecimalFormat(pattern);
        return df.format(number);
    }

    // Function to generate ticket list for a booking
    public static List<String[]> ticketListAdd(int gtickets, int stickets, String bookingId,
                                               int gCost, int sCost, int gtLeft, int stLeft) {
        List<String[]> tlist = new ArrayList<>();

        // Make sure ticket IDs are unique across all shows by adding BookingID part
        for (int i = 0; i < gtickets; i++) {
            String ticketId = bookingId + "_G" + zeroPad(gtLeft - i, 4);
            tlist.add(new String[]{ticketId, bookingId, "GLD", String.valueOf(gCost)});
        }

        for (int i = 0; i < stickets; i++) {
            String ticketId = bookingId + "_S" + zeroPad(stLeft - i, 4);
            tlist.add(new String[]{ticketId, bookingId, "SLV", String.valueOf(sCost)});
        }

        return tlist;
    }

    public static void main(String[] args) {

        // --- JDBC Connection Setup ---
        String url = "jdbc:mysql://localhost:3306/movies"; // your DB name
        String user = "root";  // your MySQL username
        String password = "Shrayana*123"; // your MySQL password

        try {
            Connection con = DriverManager.getConnection(url, user, password);
            Statement stmt = con.createStatement();

            Random rand = new Random();

            // --- Users Data ---
            String[][] users = {
                    {"100", "Amit", "Sinha"}, {"101", "Raghav", "Seth"}, {"102", "Anjali", "Gupta"},
                    {"103", "Joy", "Mathew"}, {"104", "Sudha", "Sunil"}, {"105", "Ajay", "Kumar"},
                    {"106", "Vikram", "Joshi"}, {"107", "Komal", "Agarwal"}, {"108", "Maitri", "Shah"},
                    {"109", "Bhavya", "Shastri"}, {"110", "Preeti", "Jain"}, {"111", "Shreya", "Rathod"},
                    {"112", "Aditya", "Rajesh"}, {"113", "Keerti", "Srivatsan"}, {"114", "Rahul", "Raghav"},
                    {"115", "Shrushti", "Singh"}, {"116", "Mona", "Mohammed"}, {"117", "Anushka", "Sharma"},
                    {"118", "Yohanan", "Veerappan"}, {"119", "Kamala", "Raghavendran"}, {"120", "Janice", "Fernandes"},
                    {"121", "Sachin", "Suresh"}, {"122", "Utham", "Aiyappa"}, {"123", "Pranav", "Gowda"},
                    {"124", "Krita", "Prabhu"}, {"125", "Aadrika", "Bhandarkar"}, {"126", "Sulohit", "Avvaru"},
                    {"127", "Shriya", "Bhimanadula"}, {"128", "Ashmita", "Rao"}, {"129", "Nusaiba", "Mehrunisa"}
            };

            // --- Shows Data ---
            String[][] shows = {
                    {"SHT0110001","20","60","400","350"}, {"SHT0120001","20","60","400","350"},
                    {"SHT0130001","20","60","400","350"}, {"SHT0140001","20","60","400","350"},
                    {"SHT0210001","22","64","395","325"}, {"SHT0220001","22","64","395","325"},
                    {"SHT0230001","22","64","395","325"}, {"SHT0240001","22","64","395","325"},
                    {"SHT0310001","20","50","425","350"}, {"SHT0320001","20","50","425","350"},
                    {"SHT0330001","20","50","425","350"}
            };

            int idCount = 0;

            // --- Loop through shows and generate bookings ---
            for (String[] show : shows) {
                int gtLeft = Integer.parseInt(show[1]);
                int stLeft = Integer.parseInt(show[2]);
                String showId = show[0];

                List<Integer> ulist = new ArrayList<>();
                for (int i = 0; i < users.length; i++) ulist.add(i);

                while (gtLeft + stLeft > 6 && !ulist.isEmpty()) {
                    int gtickets = (gtLeft > stLeft / 2 && gtLeft > 0) ? rand.nextInt(Math.min(gtLeft, 6)) + 1 : 0;
                    int stickets = (stLeft > 0) ? rand.nextInt(Math.min(stLeft, 6)) + 1 : 0;

                    int cost = Integer.parseInt(show[3]) * gtickets + Integer.parseInt(show[4]) * stickets;

                    int uIndex = rand.nextInt(ulist.size());
                    String[] userData = users[ulist.get(uIndex)];
                    ulist.remove(uIndex);

                    // Generate unique booking ID using UUID (no duplicates ever)
                    String bookingId = "BK" + UUID.randomUUID().toString().replace("-", "").substring(0, 6);

                    String userName = userData[1] + " " + userData[2];
                    String cardNo = String.valueOf(rand.nextLong(1000000000000000L, 10000000000000000L));

                    // --- Insert Booking ---
                    String bookingSQL = "INSERT INTO Booking (Booking_ID, No_of_Tickets, Total_Cost, Card_Number, Name_on_Card, User_ID, Show_ID) " +
                            "VALUES ('" + bookingId + "', " + (gtickets + stickets) + ", " + cost + ", '" + cardNo + "', '" +
                            userName + "', '" + userData[0] + "', '" + showId + "')";
                    stmt.executeUpdate(bookingSQL);

                    // --- Insert Tickets ---
                    List<String[]> tickets = ticketListAdd(gtickets, stickets, bookingId,
                            Integer.parseInt(show[3]), Integer.parseInt(show[4]), gtLeft, stLeft);

                    for (String[] ticket : tickets) {
                        String ticketSQL = "INSERT INTO Ticket (Ticket_ID, Booking_ID, Class, Price) " +
                                "VALUES ('" + ticket[0] + "', '" + ticket[1] + "', '" + ticket[2] + "', " + ticket[3] + ")";
                        stmt.executeUpdate(ticketSQL);
                    }

                    gtLeft -= gtickets;
                    stLeft -= stickets;
                    idCount++;
                }
            }

            System.out.println("All bookings and tickets inserted successfully without duplicates!");
            stmt.close();
            con.close();

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
