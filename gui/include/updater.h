// SPDX-License-Identifier: LicenseRef-AGPL-3.0-only-OpenSSL

#ifndef REMOPLAY_UPDATER_H
#define REMOPLAY_UPDATER_H

#include <QByteArray>
#include <QObject>
#include <QString>

class QNetworkAccessManager;
class QNetworkReply;
class QFile;

// In-app updater: looks at the "latest" GitHub release and downloads the installer for this
// platform while the app keeps running. A running program cannot replace its own files, so the
// last step is a restart: the installer swaps the files without questions and starts the app again.
class Updater : public QObject
{
	Q_OBJECT

	public:
		explicit Updater(QObject *parent = nullptr);

		enum State { Idle = 0, Checking = 1, UpToDate = 2, UpdateAvailable = 3, Downloading = 4, Ready = 5, Error = 6 };
		// manual: asked for by the user, so "up to date" and "could not check" are reported too
		void Check(bool manual);
		// downloads the update, ends in the Ready state
		void Install();
		// Ready only: starts the installer and asks the app to quit
		void Restart();
		int GetState() const { return state; }
		int GetPercent() const { return percent; }

	signals:
		void Available();
		void StateChanged();
		void Progress(int percent);
		void Failed(const QString &reason);
		// the installer has been started, the app has to quit now
		void QuitRequested();

	private:
		bool RunInstaller(const QString &path);

		QNetworkAccessManager *network;
		QNetworkReply *download = nullptr;
		QFile *download_file = nullptr;
		bool busy = false;
		void SetState(int new_state);
		int state = Idle;
		int percent = 0;
		QString ready_path;
		// SHA-256 of the installer, from the same small file that announces the build
		QByteArray expected_sha256;
};

#endif // REMOPLAY_UPDATER_H
