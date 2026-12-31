
const express = require("express");
const db = require("../utils/db");
const { authenticate, authorize } = require("../middleware/auth")
const router = express.Router();

router.get("/admin", authenticate, authorize('admin'), async (req, res) => {

    try {

        const [result] = await db.execute(
            `SELECT

            (SELECT COUNT(*)
             FROM users
             WHERE role = 'STAFF'
             AND status = 'ACTIVE') AS activeStaff,

            (SELECT COUNT(*)
             FROM courses) AS totalCourses,

            (SELECT COUNT(*)
             FROM courses
             WHERE status = 'ACTIVE') AS ongoingCourses,

            (SELECT COUNT(*)
             FROM courses
             WHERE status = 'INACTIVE') AS inactiveCourses,

            (SELECT COUNT(*)
             FROM schedules) AS totalSchedules,

            (SELECT COUNT(*)
             FROM schedules
             WHERE status = 'COMPLETED') AS completedSchedules,

            (SELECT COUNT(*)
             FROM teaching_logs) AS totalTeachingLogs,

            (SELECT COUNT(*)
             FROM teaching_logs
             WHERE status = 'APPROVED') AS approvedTeachingLogs,

            (SELECT COUNT(*)
             FROM teaching_logs
             WHERE status = 'PENDING') AS pendingTeachingLogs,

            (SELECT COUNT(*)
             FROM teaching_logs
             WHERE status = 'REJECTED') AS rejectedTeachingLogs,

            (SELECT COALESCE(SUM(hours_completed), 0)
             FROM teaching_logs
             WHERE status = 'APPROVED') AS totalApprovedHours`

        );

        res.status(200).json({
            message: "Admin dashboard details fetched successfully",
            dashboard: result[0]
        });

    } catch (error) {

        console.log("Error:", error);

        res.status(500).json({
            message: "Unable to fetch admin dashboard details",
            error: error.message
        });

    }

});

module.exports = router;
