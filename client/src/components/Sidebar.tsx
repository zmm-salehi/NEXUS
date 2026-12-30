import { NavLink } from 'react-router-dom'

const navigation = [
  { name: 'Overview', path: '/' },
  { name: 'Projects', path: '/projects' },
  { name: 'Tasks', path: '/tasks' },
  { name: 'Team', path: '/team' },
  { name: 'Settings', path: '/settings' },
]

function Sidebar() {
  return (
    <aside className="sidebar">
      <div className="sidebar-brand">
        <h2>NEXUS</h2>
        <span>Workspace</span>
      </div>

      <nav className="sidebar-navigation">
        {navigation.map((item) => (
          <NavLink
            key={item.path}
            to={item.path}
            className={({ isActive }) =>
              isActive ? 'nav-link active' : 'nav-link'
            }
          >
            {item.name}
          </NavLink>
        ))}
      </nav>

      <div className="sidebar-footer">
        <span>Workspace Version 1.0</span>
      </div>
    </aside>
  )
}

export default Sidebar