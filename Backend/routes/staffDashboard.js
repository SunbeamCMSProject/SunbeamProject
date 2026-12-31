
const express = require("express");
const db = require("../utils/db");
const { success, error } = require("../utils/apiResponse");
const { authenticate, authorize } = require("../middleware/auth")
const router = express.Router();

router.get("/staff", authenticate, authorize('staff'), async (req, res) => {

    try {

        const staffId = req.query.staff_id;

        if (!staffId) {
            return res.status(400).json(
                error("Staff ID is required")
            );
        }

        const [result] = await db.execute(
            `SELECT

            (SELECT COUNT(*)
             FROM schedules
             WHERE staff_id = ?) AS totalSchedules,

            (SELECT COUNT(*)
             FROM schedules
             WHERE staff_id = ?
             AND schedule_date >= CURDATE()
             AND status = 'SCHEDULED') AS upcomingSchedules,

            (SELECT COUNT(*)
             FROM schedules
             WHERE staff_id = ?
             AND status = 'COMPLETED') AS completedSchedules,

            (SELECT COUNT(*)
             FROM schedules
             WHERE staff_id = ?
             AND schedule_date < CURDATE()
             AND status = 'SCHEDULED') AS missedSchedules,

            (SELECT COUNT(*)
             FROM teaching_logs
             WHERE staff_id = ?) AS totalTeachingLogs,

            (SELECT COUNT(*)
             FROM teaching_logs
             WHERE staff_id = ?
             AND status = 'Approved') AS approvedTeachingLogs,

            (SELECT COUNT(*)
             FROM teaching_logs
             WHERE staff_id = ?
             AND status = 'Pending') AS pendingTeachingLogs,

            (SELECT COUNT(*)
             FROM teaching_logs
             WHERE staff_id = ?
             AND status = 'Rejected') AS rejectedTeachingLogs,

            (SELECT COALESCE(SUM(hours_completed), 0)
             FROM teaching_logs
             WHERE staff_id = ?
             AND status = 'Approved') AS totalApprovedHours`,

            [
                staffId,
                staffId,
                staffId,
                staffId,
                staffId,
                staffId,
                staffId,
                staffId,
                staffId
            ]
        );

        res.status(200).json(
            success(result[0])
        );

    } catch (err) {

        console.log("Error:", err);

        res.status(500).json(
            error("Unable to fetch staff dashboard details")
        );

    }

});

module.exports = router;
