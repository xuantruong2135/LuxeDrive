package util;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.JspWriter;
import jakarta.servlet.jsp.tagext.SimpleTagSupport;
import java.io.IOException;

/**
 * CustomTag hiển thị nhãn trạng thái đơn đặt xe (Tiêu chí 1.8 PRJ301)
 */
public class BookingStatusTag extends SimpleTagSupport {

    private int status;

    public void setStatus(int status) {
        this.status = status;
    }

    @Override
    public void doTag() throws JspException, IOException {
        JspWriter out = getJspContext().getOut();
        String label;
        String cssClass;
        switch (status) {
            case 1:
                label = "Chờ duyệt";
                cssClass = "bg-warning text-dark";
                break;
            case 2:
                label = "Đã cọc / Đã xác nhận";
                cssClass = "bg-info text-dark";
                break;
            case 3:
                label = "Đang thuê";
                cssClass = "bg-primary text-white";
                break;
            case 4:
                label = "Hoàn thành";
                cssClass = "bg-success text-white";
                break;
            case 5:
                label = "Đã hủy";
                cssClass = "bg-danger text-white";
                break;
            default:
                label = "Chờ xử lý";
                cssClass = "bg-secondary text-white";
                break;
        }
        out.print("<span class=\"badge " + cssClass + " px-3 py-2 rounded-pill\">" + label + "</span>");
    }
}
