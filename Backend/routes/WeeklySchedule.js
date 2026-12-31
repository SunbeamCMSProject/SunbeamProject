
const express = require("express");
const db = require("../utils/db");
const { authenticate, authorize } = require("../middleware/auth")
const router = express.Router();


router.post("/weekly/add", authenticate, authorize('admin'), async (req, res) => {
    const connection = await db.getConnection();
    try {
        const {
            courseId,
            moduleId,
            startDate,
            endDate,
            workingDays,
            sessions,
            createdBy
        } = req.body;
        if (!courseId || !moduleId || !startDate || !endDate ||
            !workingDays || !sessions || !createdBy) {
            return res.status(400).send("All fields are required");
        }
        if (!Array.isArray(workingDays) || !Array.isArray(sessions)) {
            return res.status(400).send("Invalid workingDays or sessions");
        }
        const validDays = [
            "sunday", "monday", "tuesday", "wednesday",
            "thursday", "friday", "saturday"
        ];

        if (workingDays.some(day =>
            !validDays.includes(day.toLowerCase())
        )) {
            return res.status(400).send("Invalid working day");
        }
        if (new Date(startDate) > new Date(endDate)) {
            return res.status(400).send("Invalid date range");
        }
        await connection.beginTransaction();
        const [course] = await connection.execute(
            "SELECT course_id FROM courses WHERE course_id = ?",
            [courseId]
        );
        const [module] = await connection.execute(
            "SELECT module_id FROM modules WHERE module_id = ? AND course_id = ?",
            [moduleId, courseId]
        );
        const [admin] = await connection.execute(
            "SELECT user_id FROM users WHERE user_id = ? AND role = 'ADMIN'",
            [createdBy]
        );
        if (!course.length || !module.length || !admin.length) {
            throw new Error("Invalid course, module or admin ID");
        }
        const workingDayNumbers = workingDays.map(day =>
            validDays.indexOf(day.toLowerCase())
        );
        const [staffList] = await connection.execute(
            "SELECT user_id FROM users WHERE role = 'STAFF' AND status = 'ACTIVE'"
        );

        const validStaffIds = staffList.map(staff => staff.user_id);
        let generatedSessions = 0;
        let generatedAssignments = 0;
        let currentDate = new Date(startDate + "T00:00:00");
        const lastDate = new Date(endDate + "T00:00:00");
        while (currentDate <= lastDate) {
            const day = currentDate.getDay();
            if (workingDayNumbers.includes(day)) {
                const scheduleDate =
                    currentDate.toISOString().split("T")[0];

                for (const session of sessions) {
                    const {
                        staffIds,
                        startTime,
                        endTime,
                        sessionType,
                        topic
                    } = session;
                    if (!Array.isArray(staffIds) || staffIds.length === 0) {
                        throw new Error("Staff IDs are required");
                    }
                    if (
                         !startTime ||
                         !endTime ||
                         !sessionType ||
                         !["theory", "lab"].includes(sessionType.toLowerCase())
                        ) {
                           throw new Error("Invalid session details: Check startTime, endTime and sessionType");
                          }
                    if (startTime >= endTime) {
                        throw new Error("Start time must be before end time");
                    }
                    for (const staffId of staffIds) {
                        if (!validStaffIds.includes(Number(staffId))) {
                            throw new Error("Invalid staff ID: " + staffId);
                        }
                        await connection.execute(
                            `INSERT INTO schedules
                            (course_id, module_id, staff_id, schedule_date,
                            start_time, end_time, session_type, topic,
                            status, created_by)
                            VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PLANNED', ?)`,
                            [
                                courseId,
                                moduleId,
                                staffId,
                                scheduleDate,
                                startTime,
                                endTime,
                                sessionType.toUpperCase() === "LAB"
                                    ? "PRACTICAL"
                                    : "THEORY",
                                topic || null,
                                createdBy
                            ]
                        );
                        generatedAssignments++;
                    }
                    generatedSessions++;
                }
            }
            currentDate.setDate(currentDate.getDate() + 1);
        }
        await connection.commit();
        res.status(201).send({
            message: "Weekly schedule created successfully",
            generatedSessions,
            generatedAssignments
        });
    } catch (error) {
        await connection.rollback();
        res.status(500).send({
            error: error.message
        });
    } finally {
        connection.release();
    }
});
router.get("/weekly/all", authenticate, authorize('admin'), async (req, res) => {
    try {
        const [rows] = await db.execute(
            `SELECT
                s.*,
                c.course_name,
                m.module_name,
                u.name AS staff_name
            FROM schedules s
            JOIN courses c ON s.course_id = c.course_id
            JOIN modules m ON s.module_id = m.module_id
            JOIN users u ON s.staff_id = u.user_id
            ORDER BY s.schedule_date, s.start_time`
        );
        res.send(rows);
    } catch (error) {
        res.status(500).send(error.message);
    }
});
router.get("/weekly/:weeklyScheduleId", authenticate, authorize('admin'), async (req, res) => {
    try {
        const { weeklyScheduleId } = req.params;
        const [rows] = await db.execute(
            `SELECT
                s.*,
                c.course_name,
                m.module_name,
                u.name AS staff_name
            FROM schedules s
            JOIN courses c ON s.course_id = c.course_id
            JOIN modules m ON s.module_id = m.module_id
            JOIN users u ON s.staff_id = u.user_id
            WHERE s.schedule_id = ?`,
            [weeklyScheduleId]
        );
        if (rows.length === 0) {
            return res.status(404).send("Schedule not found");
        }
        res.send(rows[0]);
    } catch (error) {
        res.status(500).send(error.message);
    }
});
router.put("/weekly/:weeklyScheduleId", authenticate, authorize('admin'), async (req, res) => {
    try {
        const { weeklyScheduleId } = req.params;
        const {
            courseId,
            moduleId,
            staffId,
            scheduleDate,
            startTime,
            endTime,
            sessionType,
            topic,
            status
        } = req.body;
        const [result] = await db.execute(
            `UPDATE schedules
            SET course_id = ?,
                module_id = ?,
                staff_id = ?,
                schedule_date = ?,
                start_time = ?,
                end_time = ?,
                session_type = ?,
                topic = ?,
                status = ?
            WHERE schedule_id = ?`,
            [
                courseId,
                moduleId,
                staffId,
                scheduleDate,
                startTime,
                endTime,
                sessionType,
                topic,
                status,
                weeklyScheduleId
            ]
        );
        if (result.affectedRows === 0) {
            return res.status(404).send("Schedule not found");
        }
        res.send("Schedule updated successfully");
    } catch (error) {
        res.status(500).send(error.message);
    }
});
router.delete("/weekly/:weeklyScheduleId", authenticate, authorize('admin'), async (req, res) => {
    try {
        const { weeklyScheduleId } = req.params;

        const [logs] = await db.execute(
            "SELECT log_id FROM teaching_logs WHERE schedule_id = ?",
            [weeklyScheduleId]
        );
        if (logs.length > 0) {
            return res.status(400).send(
                "Schedule cannot be deleted because teaching log exists"
            );
        }
        const [result] = await db.execute(
            "DELETE FROM schedules WHERE schedule_id = ?",
            [weeklyScheduleId]
        );
        if (result.affectedRows === 0) {
            return res.status(404).send("Schedule not found");
        }
        res.send("Schedule deleted successfully");

    } catch (error) {
        res.status(500).send(error.message);
    }
});
module.exports = router;
