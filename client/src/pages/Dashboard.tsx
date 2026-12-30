
import '../App.css'

const projects = [
  { name: 'Website Redesign', category: 'Design', progress: 75, color: 'blue', tasks: '12 / 16', date: 'Jan 05' },
  { name: 'Mobile Application', category: 'Development', progress: 45, color: 'purple', tasks: '9 / 20', date: 'Jan 12' },
  { name: 'Marketing Campaign', category: 'Marketing', progress: 90, color: 'green', tasks: '18 / 20', date: 'Jan 02' },
]

const activities = [
  { initials: 'AM', name: 'Alex Morgan', action: 'completed a task in', project: 'Website Redesign', time: '10 min ago' },
  { initials: 'JD', name: 'James Davis', action: 'created a project', project: 'Mobile Application', time: '1 hour ago' },
  { initials: 'SL', name: 'Sarah Lee', action: 'commented on', project: 'Marketing Campaign', time: '3 hours ago' },
]

function Dashboard() {
  return (
    <div className="app">
      <aside className="sidebar">
        <div className="brand">
          <div className="brand-icon">N</div>
          <span>NEXUS</span>
        </div>

        <div className="workspace">
          <div className="workspace-icon">W</div>
          <div>
            <strong>Workspace</strong>
            <small>Personal workspace</small>
          </div>
          <span className="workspace-arrow">⌄</span>
        </div>

        <div className="nav-label">MENU</div>
        <nav className="navigation">
          <a className="nav-item active" href="#dashboard"><span>◫</span> Dashboard</a>
          <a className="nav-item" href="#projects"><span>▦</span> Projects</a>
          <a className="nav-item" href="#tasks"><span>✓</span> My Tasks</a>
          <a className="nav-item" href="#team"><span>♙</span> Team</a>
          <a className="nav-item" href="#calendar"><span>▣</span> Calendar</a>
        </nav>

        <div className="nav-label tools-label">PREFERENCES</div>
        <nav className="navigation">
          <a className="nav-item" href="#settings"><span>⚙</span> Settings</a>
          <a className="nav-item" href="#help"><span>ⓘ</span> Help & Support</a>
        </nav>

        <div className="sidebar-bottom">
          <div className="upgrade-card">
            <div className="upgrade-icon">✦</div>
            <strong>Upgrade your plan</strong>
            <p>Get more features and unlock your team's potential.</p>
            <button>Explore plans <span>→</span></button>
          </div>
          <div className="profile">
            <div className="avatar user-avatar">MM</div>
            <div className="profile-info">
              <strong>Mohammad Mahdi</strong>
              <small>Administrator</small>
            </div>
            <span>•••</span>
          </div>
        </div>
      </aside>

      <main className="main-content" id="dashboard">
        <header className="topbar">
          <div className="breadcrumb">Workspace <span>/</span> <strong>Dashboard</strong></div>
          <div className="top-actions">
            <button className="icon-button" aria-label="Search">⌕</button>
            <button className="icon-button notification" aria-label="Notifications">♧</button>
            <div className="avatar user-avatar">MM</div>
          </div>
        </header>

        <div className="dashboard-content">
          <section className="welcome-section">
            <div>
              <div className="date-label">WEDNESDAY, DECEMBER 30, 2026</div>
              <h1>Good evening, Mohammad <span>✦</span></h1>
              <p>Here's what's happening with your workspace today.</p>
            </div>
            <button className="primary-button"><span>＋</span> Create project</button>
          </section>

          <section className="stats-grid">
            <article className="stat-card">
              <div className="stat-top"><span>Total Projects</span><span className="stat-icon blue-bg">▦</span></div>
              <div className="stat-number">24</div>
              <div className="stat-foot"><span className="positive">↗ 12%</span> <span>from last month</span></div>
            </article>
            <article className="stat-card">
              <div className="stat-top"><span>Active Tasks</span><span className="stat-icon purple-bg">✓</span></div>
              <div className="stat-number">48</div>
              <div className="stat-foot"><span className="positive">↗ 8%</span> <span>from last month</span></div>
            </article>
            <article className="stat-card">
              <div className="stat-top"><span>Team Members</span><span className="stat-icon green-bg">♙</span></div>
              <div className="stat-number">12</div>
              <div className="stat-foot"><span className="positive">↗ 2</span> <span>new members</span></div>
            </article>
            <article className="stat-card">
              <div className="stat-top"><span>Completed Tasks</span><span className="stat-icon orange-bg">✓</span></div>
              <div className="stat-number">156</div>
              <div className="stat-foot"><span className="positive">↗ 18%</span> <span>from last month</span></div>
            </article>
          </section>

          <section className="content-grid">
            <div className="panel projects-panel" id="projects">
              <div className="panel-heading">
                <div><h2>Recent Projects</h2><p>Track progress across your projects</p></div>
                <button className="text-button">View all →</button>
              </div>
              <div className="project-list">
                {projects.map((project) => (
                  <article className="project-row" key={project.name}>
                    <div className={`project-symbol ${project.color}`}>▦</div>
                    <div className="project-main">
                      <div className="project-title"><strong>{project.name}</strong><span>{project.category}</span></div>
                      <div className="progress-track"><div className={`progress-fill ${project.color}`} style={{ width: `${project.progress}%` }} /></div>
                      <div className="project-meta"><span>{project.progress}% completed</span><span>{project.tasks} tasks</span></div>
                    </div>
                    <div className="project-date">{project.date}</div>
                  </article>
                ))}
              </div>
            </div>

            <div className="panel activity-panel">
              <div className="panel-heading">
                <div><h2>Recent Activity</h2><p>What's happening in your team</p></div>
                <button className="more-button" aria-label="More options">•••</button>
              </div>
              <div className="activity-list">
                {activities.map((activity) => (
                  <article className="activity-item" key={activity.name}>
                    <div className="avatar activity-avatar">{activity.initials}</div>
                    <div className="activity-description">
                      <p><strong>{activity.name}</strong> {activity.action} <b>{activity.project}</b></p>
                      <small>{activity.time}</small>
                    </div>
                  </article>
                ))}
              </div>
              <button className="activity-link">View all activity →</button>
            </div>
          </section>

          <section className="bottom-panel panel">
            <div>
              <span className="bottom-icon">✦</span>
              <div><h2>Keep your momentum going!</h2><p>You're making great progress. Keep your projects moving forward.</p></div>
            </div>
            <button className="secondary-button">Explore tasks →</button>
          </section>

          <footer>© 2026 NEXUS. Built for better collaboration.</footer>
        </div>
      </main>
    </div>
  )
}

export default Dashboard
