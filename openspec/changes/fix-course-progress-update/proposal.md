# Proposal: Fix Immediate Course Progress Bar Update

## Problem
Completing a course activity updates `lessonsTable.progressStatus` and calls `markLessonCompleted`, but `coursesTable.completedLessons` and `coursesTable.progress` are not updated until `refreshCourses()` runs on a manual refresh or app restart.

## Solution
Update `AppDatabase.updateLessonProgress` to atomically adjust `coursesTable.completedLessons` and `coursesTable.progress` inside the same database transaction when a lesson's completion status changes, resolving `courseId` from the lesson or its parent chapter. Because `CourseList` and `courseDetail` stream directly from `coursesTable`, all course progress UI (`CourseCard`, etc.) updates immediately across both lesson and exam completion paths.
