package controller.user;

import dal.ReviewDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Review;

public class ReviewServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        response.sendRedirect(request.getContextPath() + "/cars");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        Account account = (session != null) ? (Account) session.getAttribute("account") : null;
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login?error=RequireLogin");
            return;
        }

        int carId = 1;
        int rating = 5;
        try {
            carId = Integer.parseInt(request.getParameter("carId"));
        } catch (Exception ignored) {
        }
        try {
            rating = Integer.parseInt(request.getParameter("rating"));
            if (rating < 1) rating = 1;
            if (rating > 5) rating = 5;
        } catch (Exception ignored) {
        }

        String comment = request.getParameter("comment");
        if (comment == null || comment.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/car-detail?id=" + carId + "&reviewMsg=EmptyComment#reviewsSection");
            return;
        }

        ReviewDAO reviewDAO = new ReviewDAO();
        reviewDAO.addReview(account.getId(), carId, rating, comment.trim());

        response.sendRedirect(request.getContextPath() + "/car-detail?id=" + carId + "&reviewMsg=Success#reviewsSection");
    }

    @Override
    public String getServletInfo() {
        return "ReviewServlet - Danh gia va binh luan xe sau chuyen di";
    }
}
