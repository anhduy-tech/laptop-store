package com.lapstore.staff.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.lang.reflect.Field;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Optional;
import java.util.Set;

import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.password.PasswordEncoder;

import com.lapstore.common.exception.BusinessException;
import com.lapstore.inventory.domain.Branch;
import com.lapstore.inventory.repo.BranchRepository;
import com.lapstore.sales.repo.CustomerOrderRepository;
import com.lapstore.staff.domain.AppUser;
import com.lapstore.staff.domain.Attendance;
import com.lapstore.staff.domain.ShiftAssignment;
import com.lapstore.staff.domain.ShiftTemplate;
import com.lapstore.staff.dto.ShiftAssignCommand;
import com.lapstore.staff.dto.ShiftRow;
import com.lapstore.staff.repo.AppUserRepository;
import com.lapstore.staff.repo.AttendanceRepository;
import com.lapstore.staff.repo.RoleRepository;
import com.lapstore.staff.repo.ShiftAssignmentRepository;
import com.lapstore.staff.repo.ShiftHandoverRepository;
import com.lapstore.staff.repo.ShiftTemplateRepository;
import com.lapstore.staff.repo.UserRoleRepository;

class StaffServiceShiftTest {
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");

    private final AppUserRepository users = mock(AppUserRepository.class);
    private final RoleRepository roles = mock(RoleRepository.class);
    private final UserRoleRepository userRoles = mock(UserRoleRepository.class);
    private final BranchRepository branches = mock(BranchRepository.class);
    private final ShiftTemplateRepository templates = mock(ShiftTemplateRepository.class);
    private final ShiftAssignmentRepository assignments = mock(ShiftAssignmentRepository.class);
    private final AttendanceRepository attendance = mock(AttendanceRepository.class);
    private final ShiftHandoverRepository handovers = mock(ShiftHandoverRepository.class);
    private final CustomerOrderRepository orders = mock(CustomerOrderRepository.class);
    private final PasswordEncoder encoder = mock(PasswordEncoder.class);

    private final StaffServiceImpl service = new StaffServiceImpl(
            users, roles, userRoles, branches, templates, assignments,
            attendance, handovers, orders, encoder);

    @Test
    void shiftsMarksCheckedInAndCompletedShiftsAsNotEditable() {
        LocalDate today = LocalDate.now(ZONE);
        AppUser staff = user(10L, "sales01", "Nguyễn Lan", true);
        ShiftTemplate morning = template(1L, "Ca sáng", "08:00", "12:00");
        Branch branch = branch(2L, "Lapstore Hà Đông");

        ShiftAssignment scheduled = assignment(101L, staff, morning, branch, today.plusDays(1), "SCHEDULED");
        ShiftAssignment checkedIn = assignment(102L, staff, morning, branch, today, "SCHEDULED");
        ShiftAssignment completed = assignment(103L, staff, morning, branch, today.minusDays(1), "COMPLETED");

        Attendance attCheckedIn = new Attendance();
        attCheckedIn.setAssignment(checkedIn);
        attCheckedIn.setCheckIn(Instant.now());

        when(assignments.findByWorkDateBetweenOrderByWorkDateAscIdAsc(any(), any()))
                .thenReturn(List.of(scheduled, checkedIn, completed));
        when(attendance.findByAssignment_IdIn(List.of(101L, 102L, 103L))).thenReturn(List.of(attCheckedIn));
        when(handovers.findAssignmentIdsWithHandover(any())).thenReturn(Set.of());
        when(orders.findShiftAssignmentIdsWithOrders(any())).thenReturn(Set.of());
        when(assignments.findIdsWithLeaveRequest(any())).thenReturn(Set.of());

        List<ShiftRow> rows = service.shifts();
        assertEquals(3, rows.size());

        assertTrue(rows.get(0).editable());
        assertEquals("Chưa vào ca", rows.get(0).statusLabel());

        assertFalse(rows.get(1).editable());
        assertEquals("Đã vào ca", rows.get(1).statusLabel());

        assertFalse(rows.get(2).editable());
        assertEquals("Đã kết ca", rows.get(2).statusLabel());
    }

    @Test
    void updateShiftSucceedsForUncheckedScheduledShift() {
        LocalDate tomorrow = LocalDate.now(ZONE).plusDays(1);
        LocalDate nextDay = tomorrow.plusDays(1);
        AppUser staff1 = user(10L, "sales01", "Nguyễn Lan", true);
        AppUser staff2 = user(11L, "sales02", "Trần Nam", true);
        ShiftTemplate morning = template(1L, "Ca sáng", "08:00", "12:00");
        ShiftTemplate afternoon = template(2L, "Ca chiều", "13:00", "17:30");
        Branch b1 = branch(1L, "CN Hà Đông");
        Branch b2 = branch(2L, "CN Cầu Giấy");
        ShiftAssignment existing = assignment(200L, staff1, morning, b1, tomorrow, "SCHEDULED");

        when(assignments.findDetailById(200L)).thenReturn(Optional.of(existing));
        when(attendance.existsByAssignment_Id(200L)).thenReturn(false);
        when(handovers.existsByAssignment_Id(200L)).thenReturn(false);
        when(orders.existsByShiftAssignment_Id(200L)).thenReturn(false);
        when(assignments.hasLeaveRequest(200L)).thenReturn(false);
        when(users.findByIdAndDeletedAtIsNull(11L)).thenReturn(Optional.of(staff2));
        when(templates.findById(2L)).thenReturn(Optional.of(afternoon));
        when(branches.findById(2L)).thenReturn(Optional.of(b2));
        when(assignments.existsByStaff_IdAndWorkDateAndShiftTemplate_IdAndIdNot(11L, nextDay, 2L, 200L))
                .thenReturn(false);
        when(assignments.findByStaff_IdAndWorkDateAndStatusNot(11L, nextDay, "CANCELLED"))
                .thenReturn(List.of(existing));

        service.updateShift(200L, new ShiftAssignCommand(11L, 2L, 2L, nextDay));

        assertEquals(staff2, existing.getStaff());
        assertEquals(afternoon, existing.getShiftTemplate());
        assertEquals(b2, existing.getBranch());
        assertEquals(nextDay, existing.getWorkDate());
        verify(assignments).save(existing);
    }

    @Test
    void updateShiftBlocksCheckedInShift() {
        LocalDate today = LocalDate.now(ZONE);
        ShiftAssignment existing = assignment(300L, user(10L, "sales01", "Lan", true),
                template(1L, "Ca sáng", "08:00", "12:00"), branch(1L, "CN1"), today, "SCHEDULED");
        when(assignments.findDetailById(300L)).thenReturn(Optional.of(existing));
        when(attendance.existsByAssignment_Id(300L)).thenReturn(true);

        BusinessException ex = assertThrows(BusinessException.class,
                () -> service.updateShift(300L, new ShiftAssignCommand(10L, 1L, 1L, today.plusDays(1))));
        assertTrue(ex.getMessage().contains("đã chấm công"));
        verify(assignments, never()).save(any());
    }

    @Test
    void deleteShiftSucceedsForUncheckedScheduledShift() {
        LocalDate tomorrow = LocalDate.now(ZONE).plusDays(1);
        ShiftAssignment existing = assignment(400L, user(10L, "sales01", "Lan", true),
                template(1L, "Ca sáng", "08:00", "12:00"), branch(1L, "CN1"), tomorrow, "SCHEDULED");
        when(assignments.findDetailById(400L)).thenReturn(Optional.of(existing));
        when(attendance.existsByAssignment_Id(400L)).thenReturn(false);
        when(handovers.existsByAssignment_Id(400L)).thenReturn(false);
        when(orders.existsByShiftAssignment_Id(400L)).thenReturn(false);
        when(assignments.hasLeaveRequest(400L)).thenReturn(false);

        service.deleteShift(400L);

        verify(assignments).delete(existing);
    }

    @Test
    void deleteShiftBlocksCheckedInOrCompletedShift() {
        LocalDate today = LocalDate.now(ZONE);
        ShiftAssignment checkedIn = assignment(401L, user(10L, "sales01", "Lan", true),
                template(1L, "Ca sáng", "08:00", "12:00"), branch(1L, "CN1"), today, "SCHEDULED");
        when(assignments.findDetailById(401L)).thenReturn(Optional.of(checkedIn));
        when(attendance.existsByAssignment_Id(401L)).thenReturn(true);

        BusinessException ex1 = assertThrows(BusinessException.class, () -> service.deleteShift(401L));
        assertTrue(ex1.getMessage().contains("đã chấm công"));
        verify(assignments, never()).delete(any());

        ShiftAssignment completed = assignment(402L, user(10L, "sales01", "Lan", true),
                template(1L, "Ca sáng", "08:00", "12:00"), branch(1L, "CN1"), today.minusDays(1), "COMPLETED");
        when(assignments.findDetailById(402L)).thenReturn(Optional.of(completed));
        when(attendance.existsByAssignment_Id(402L)).thenReturn(false);

        BusinessException ex2 = assertThrows(BusinessException.class, () -> service.deleteShift(402L));
        assertTrue(ex2.getMessage().contains("đã kết thúc"));
        verify(assignments, never()).delete(eq(completed));
    }

    @Test
    void assignShiftRejectsPastDate() {
        LocalDate yesterday = LocalDate.now(ZONE).minusDays(1);
        BusinessException ex = assertThrows(BusinessException.class,
                () -> service.assignShift(new ShiftAssignCommand(10L, 1L, 1L, yesterday)));
        assertTrue(ex.getMessage().contains("quá khứ"));
    }

    private static AppUser user(Long id, String username, String fullName, boolean active) {
        AppUser u = new AppUser();
        setId(u, id);
        u.setUsername(username);
        u.setFullName(fullName);
        u.setActive(active);
        return u;
    }

    private static ShiftTemplate template(Long id, String name, String start, String end) {
        ShiftTemplate t = new ShiftTemplate();
        setId(t, id);
        t.setName(name);
        t.setStartTime(start);
        t.setEndTime(end);
        t.setActive(true);
        return t;
    }

    private static Branch branch(Long id, String name) {
        Branch b = new Branch();
        setId(b, id);
        b.setName(name);
        b.setActive(true);
        return b;
    }

    private static ShiftAssignment assignment(Long id, AppUser staff, ShiftTemplate t, Branch b, LocalDate date,
            String status) {
        ShiftAssignment a = new ShiftAssignment();
        setId(a, id);
        a.setStaff(staff);
        a.setShiftTemplate(t);
        a.setBranch(b);
        a.setWorkDate(date);
        a.setStatus(status);
        return a;
    }

    private static void setId(Object entity, Long id) {
        try {
            Field f = entity.getClass().getDeclaredField("id");
            f.setAccessible(true);
            f.set(entity, id);
        } catch (ReflectiveOperationException e) {
            throw new IllegalStateException(e);
        }
    }
}
