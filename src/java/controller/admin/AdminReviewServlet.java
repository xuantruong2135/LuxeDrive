package controller.admin;

import dal.ReviewDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Review;

public class AdminReviewServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Account currentAdmin = (session != null) ? (Account) session.getAttribute("account") : null;
        if (currentAdmin == null || currentAdmin.getRole() != 1) {
            response.sendRedirect("login?error=AccessDenied");
            return;
        }

        ReviewDAO reviewDAO = new ReviewDAO();
        String action = request.getParameter("action");

        if ("delete".equalsIgnoreCase(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                reviewDAO.deleteReview(id);
                response.sendRedirect("admin-reviews?msg=Deleted");
                return;
            } catch (Exception ignored) {
            }
        } else if ("toggleStatus".equalsIgnoreCase(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                int newStatus = Integer.parseInt(request.getParameter("status"));
                reviewDAO.updateReviewStatus(id, newStatus);
                response.sendRedirect("admin-reviews?msg=StatusUpdated");
                return;
            } catch (Exception ignored) {
            }
        }

        List<Review> listReviews = reviewDAO.getAllReviewsForAdmin();
        request.setAttribute("listReviews", listReviews);
        request.getRequestDispatcher("admin-reviews.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        Account currentAdmin = (session != null) ? (Account) session.getAttribute("account") : null;
        if (currentAdmin == null || currentAdmin.getRole() != 1) {
            response.sendRedirect("login?error=AccessDenied");
            return;
        }

        String action = request.getParameter("action");
        ReviewDAO reviewDAO = new ReviewDAO();

        if ("reply".equalsIgnoreCase(action)) {
            try {
                int reviewId = Integer.parseInt(request.getParameter("reviewId"));
                String adminReply = request.getParameter("adminReply");
                reviewDAO.replyToReview(reviewId, adminReply != null ? adminReply.trim() : "");
                response.sendRedirect("admin-reviews?msg=ReplySaved");
                return;
            } catch (Exception ignored) {
            }
        }

        response.sendRedirect("admin-reviews");
    }

    @Override
    public String getServletInfo() {
        return "AdminReviewServlet - Phan hoi binh luan va duyet danh gia cua khach hang";
    }
}
