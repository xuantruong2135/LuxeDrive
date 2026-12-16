package util;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import jakarta.mail.internet.MimeUtility;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

public class EmailService {

    private static String lastError = "";

    public static String getLastError() {
        return lastError;
    }

    public static String getSenderEmail() {
        return SENDER_EMAIL;
    }

    // Tài khoản gửi email hệ thống (Gmail SMTP) — cấu hình qua biến môi trường
    private static final String SENDER_EMAIL = System.getenv("LUXEDRIVE_SMTP_EMAIL") != null
            ? System.getenv("LUXEDRIVE_SMTP_EMAIL")
            : "your-email@gmail.com";
    private static final String SENDER_PASS = System.getenv("LUXEDRIVE_SMTP_PASS") != null
            ? System.getenv("LUXEDRIVE_SMTP_PASS")
            : "your-gmail-app-password";

    private static Session createSession() {
        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.ssl.protocols", "TLSv1.2");
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "10000");

        return Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SENDER_EMAIL, SENDER_PASS);
            }
        });
    }

    /**
     * Gửi email chứa mật khẩu mới về địa chỉ Gmail của khách hàng.
     */
    public static boolean sendNewPassword(String toEmail, String fullName, String username, String newPassword) {
        try {
            Session session = createSession();
            MimeMessage msg = new MimeMessage(session);

            msg.setFrom(new InternetAddress(
                    SENDER_EMAIL,
                    MimeUtility.encodeText("LUXE DRIVE Concierge", StandardCharsets.UTF_8.name(), "B")
            ));
            msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail, false));
            msg.setSubject(
                    MimeUtility.encodeText("[LUXE DRIVE] Mật khẩu đăng nhập mới của bạn", StandardCharsets.UTF_8.name(), "B"),
                    StandardCharsets.UTF_8.name()
            );

            String body = buildPasswordEmailHtml(fullName, username, newPassword);
            msg.setText(body, StandardCharsets.UTF_8.name(), "html");

            Transport.send(msg);
            System.out.println("EmailService: Đã gửi mật khẩu mới thành công tới: " + toEmail);
            return true;
        } catch (Exception e) {
            lastError = e.getMessage();
System.out.println("EmailService error: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    private static String buildPasswordEmailHtml(String fullName, String username, String newPassword) {
        String name = (fullName != null && !fullName.trim().isEmpty()) ? escapeHtml(fullName) : "Quý khách";
        String user = (username != null && !username.trim().isEmpty()) ? escapeHtml(username) : "";

        return "<!DOCTYPE html>"
                + "<html lang='vi'>"
                + "<head>"
                + "  <meta charset='UTF-8'>"
                + "  <meta http-equiv='Content-Type' content='text/html; charset=UTF-8'>"
                + "  <meta name='viewport' content='width=device-width, initial-scale=1.0'>"
                + "  <title>Khôi phục mật khẩu - LUXE DRIVE</title>"
                + "</head>"
                + "<body style='margin:0; padding:30px 15px; background-color:#0d0d0f; font-family:Arial, Helvetica, sans-serif; color:#e0e0e0;'>"
                + "  <div style='max-width:580px; margin:0 auto; background-color:#18181b; border:1px solid #27272a; border-radius:16px; overflow:hidden; box-shadow:0 10px 30px rgba(0,0,0,0.6);'>"
                + "    <div style='background:linear-gradient(135deg, #18181b 0%, #27272a 100%); padding:28px 32px; border-bottom:1px solid #3f3f46; text-align:center;'>"
                + "      <div style='color:#c5a880; font-size:22px; font-weight:700; letter-spacing:3px;'>LUXE DRIVE</div>"
                + "      <div style='color:#a1a1aa; font-size:12px; letter-spacing:1px; margin-top:4px;'>EXCLUSIVE CAR CONCIERGE</div>"
                + "    </div>"
                + "    <div style='padding:32px; line-height:1.7; font-size:15px; color:#d4d4d8;'>"
                + "      <p style='margin:0 0 16px; font-size:16px;'>Kính chào <strong>" + name + "</strong>,</p>"
                + "      <p style='margin:0 0 16px;'>Theo yêu cầu khôi phục thông tin, hệ thống LUXE DRIVE đã cấp lại mật khẩu đăng nhập cho tài khoản: <strong style='color:#c5a880;'>" + user + "</strong>.</p>"
                + "      <div style='background-color:#09090b; border:1px dashed #c5a880; border-radius:12px; padding:20px; text-align:center; margin:24px 0;'>"
                + "        <div style='color:#a1a1aa; font-size:12px; text-transform:uppercase; letter-spacing:1px; margin-bottom:8px;'>Mật khẩu tạm thời của bạn</div>"
                + "        <div style='font-family:Consolas, monospace; font-size:26px; font-weight:700; color:#e4d2ba; letter-spacing:2px;'>" + escapeHtml(newPassword) + "</div>"
                + "      </div>"
                + "      <p style='margin:0 0 12px; font-size:14px; color:#a1a1aa;'>⚠️ <strong>Lưu ý bảo mật:</strong></p>"
                + "      <ul style='margin:0 0 20px; padding-left:20px; font-size:13.5px; color:#a1a1aa; line-height:1.6;'>"
                + "        <li>Vui lòng đăng nhập và đổi lại mật khẩu cá nhân ngay sau khi nhận được thư này.</li>"
                + "        <li>Không chia sẻ mật khẩu này cho bất kỳ ai khác.</li>"
                + "        <li>Nếu bạn không yêu cầu cấp lại mật khẩu, vui lòng liên hệ hotline <strong>1900 1234</strong> để được hỗ trợ khóa tài khoản.</li>"
                + "      </ul>"
                + "    </div>"
                + "    <div style='background-color:#09090b; padding:20px 32px; border-top:1px solid #27272a; text-align:center; font-size:12px; color:#71717a;'>"
                + "      © 2026 LUXE DRIVE Việt Nam. Mọi quyền được bảo lưu."
                + "    </div>"
                + "  </div>"
                + "</body>"
                + "</html>";
    }

    private static String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    }
