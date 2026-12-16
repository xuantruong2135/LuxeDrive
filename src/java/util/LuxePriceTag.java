package util;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.JspWriter;
import jakarta.servlet.jsp.tagext.SimpleTagSupport;
import java.io.IOException;
import java.text.NumberFormat;
import java.util.Locale;

/**
 * CustomTag định dạng tiền tệ VNĐ chuẩn PRJ301 (Tiêu chí 1.8)
 */
public class LuxePriceTag extends SimpleTagSupport {

    private double amount;
    private boolean showUnit = true;

    public void setAmount(double amount) {
        this.amount = amount;
    }

    public void setShowUnit(boolean showUnit) {
        this.showUnit = showUnit;
    }

    @Override
    public void doTag() throws JspException, IOException {
        JspWriter out = getJspContext().getOut();
        NumberFormat fmt = NumberFormat.getInstance(new Locale("vi", "VN"));
        out.print(fmt.format(Math.round(amount)) + (showUnit ? " ₫" : ""));
    }
}
